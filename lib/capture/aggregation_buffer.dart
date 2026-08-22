import 'repeat_collapser.dart';

/// Per-segment counters accumulated in memory between flushes.
class SegmentCounters {
  SegmentCounters({required this.applicationSlot, required this.startedAtMs});

  /// Native app-slot id, resolved to an application row at flush time. Null in
  /// Private mode, where no application is ever written to disk.
  final int? applicationSlot;
  final int startedAtMs;

  int endedAtMs = 0;
  int totalPresses = 0;
  int characterLikePresses = 0;
  int correctionPresses = 0;
  int activeTypingMs = 0;

  final Map<String, int> keyPresses = {};
  final Map<String, int> keyRepeats = {};
  final Map<String, int> keyHoldMs = {};

  bool get isEmpty => totalPresses == 0;
}

/// Per-application deltas within a flush window, keyed by native app slot.
class AppDelta {
  int totalPresses = 0;
  int characterLikePresses = 0;
  int correctionPresses = 0;
  int activeTypingMs = 0;

  void absorb(AppDelta o) {
    totalPresses += o.totalPresses;
    characterLikePresses += o.characterLikePresses;
    correctionPresses += o.correctionPresses;
    activeTypingMs += o.activeTypingMs;
  }
}

/// Additive deltas awaiting a flush (TDD §5.7).
///
/// Everything here is a delta rather than a total, so a flush is a set of
/// `x = x + delta` upserts in one transaction. That makes a partially applied
/// flush impossible and a retried flush harmless — the two properties the
/// crash-safety requirement actually needs.
class AggregationDelta {
  final Map<String, int> dailyKeyPresses = {};
  final Map<String, int> chordCounts = {};
  final Map<int, int> hourlyPresses = {};

  /// Per-application counters, written on every flush rather than only when a
  /// session closes. Writing these at session close made per-application
  /// numbers invisible until a session ended — up to the full idle timeout, or
  /// until the app restarted.
  final Map<int, AppDelta> appDeltas = {};

  int totalPresses = 0;
  int characterLikePresses = 0;
  int correctionPresses = 0;
  int activeTypingMs = 0;

  bool get isEmpty => totalPresses == 0 && activeTypingMs == 0;

  int get entryCount =>
      dailyKeyPresses.length +
      chordCounts.length +
      hourlyPresses.length +
      appDeltas.length;

  void clear() {
    dailyKeyPresses.clear();
    chordCounts.clear();
    hourlyPresses.clear();
    appDeltas.clear();
    totalPresses = 0;
    characterLikePresses = 0;
    correctionPresses = 0;
    activeTypingMs = 0;
  }

  /// Folds [other] into this buffer. Used when a flush fails and its deltas
  /// must be carried forward rather than lost.
  void absorb(AggregationDelta other) {
    other.dailyKeyPresses.forEach((k, v) =>
        dailyKeyPresses[k] = (dailyKeyPresses[k] ?? 0) + v);
    other.chordCounts
        .forEach((k, v) => chordCounts[k] = (chordCounts[k] ?? 0) + v);
    other.hourlyPresses
        .forEach((k, v) => hourlyPresses[k] = (hourlyPresses[k] ?? 0) + v);
    other.appDeltas.forEach(
        (k, v) => appDeltas.putIfAbsent(k, AppDelta.new).absorb(v));
    totalPresses += other.totalPresses;
    characterLikePresses += other.characterLikePresses;
    correctionPresses += other.correctionPresses;
    activeTypingMs += other.activeTypingMs;
  }
}

/// Accumulates presses into both the open segment and the pending flush delta.
///
/// Segment totals and daily totals are incremented from the same call, which is
/// what keeps the PRD §8.7 invariants true by construction instead of requiring
/// a reconciliation pass.
class AggregationBuffer {
  AggregationBuffer();

  AggregationDelta delta = AggregationDelta();
  SegmentCounters? _segment;

  SegmentCounters? get segment => _segment;

  void openSegment({required int? applicationSlot, required int startedAtMs}) {
    _segment =
        SegmentCounters(applicationSlot: applicationSlot, startedAtMs: startedAtMs);
  }

  /// Detaches the open segment for persistence, returning null if nothing was
  /// typed in it — empty segments are never written.
  SegmentCounters? closeSegment(int endedAtMs) {
    final s = _segment;
    _segment = null;
    if (s == null || s.isEmpty) return null;
    s.endedAtMs = endedAtMs;
    return s;
  }

  void recordPress(KeyPress press, {required int localHour}) {
    final s = _segment;
    if (s != null) {
      s.totalPresses++;
      s.keyPresses[press.keyId] = (s.keyPresses[press.keyId] ?? 0) + 1;
      if (press.category.isCharacterLike) s.characterLikePresses++;
      if (press.category.isCorrection) s.correctionPresses++;
    }

    delta.totalPresses++;
    delta.dailyKeyPresses[press.keyId] =
        (delta.dailyKeyPresses[press.keyId] ?? 0) + 1;
    delta.hourlyPresses[localHour] = (delta.hourlyPresses[localHour] ?? 0) + 1;
    if (press.category.isCharacterLike) delta.characterLikePresses++;
    if (press.category.isCorrection) delta.correctionPresses++;

    final slot = s?.applicationSlot;
    if (slot != null) {
      final app = delta.appDeltas.putIfAbsent(slot, AppDelta.new);
      app.totalPresses++;
      if (press.category.isCharacterLike) app.characterLikePresses++;
      if (press.category.isCorrection) app.correctionPresses++;
    }

    if (press.heldModifiers.isNotEmpty) {
      final chord = _composeChord(press.heldModifiers, press.keyId);
      delta.chordCounts[chord] = (delta.chordCounts[chord] ?? 0) + 1;
    }
  }

  void recordRelease(KeyRelease release) {
    final s = _segment;
    if (s == null) return;
    if (release.repeatCount > 0) {
      s.keyRepeats[release.keyId] =
          (s.keyRepeats[release.keyId] ?? 0) + release.repeatCount;
    }
    if (release.holdMs > 0) {
      s.keyHoldMs[release.keyId] =
          (s.keyHoldMs[release.keyId] ?? 0) + release.holdMs;
    }
  }

  /// Adds an active-time increment to both the segment and the pending delta.
  void addActiveMs(int ms) {
    _segment?.activeTypingMs += ms;
    delta.activeTypingMs += ms;
    final slot = _segment?.applicationSlot;
    if (slot != null) {
      delta.appDeltas.putIfAbsent(slot, AppDelta.new).activeTypingMs += ms;
    }
  }

  /// Hands the pending delta to the caller and installs a fresh one. The caller
  /// is responsible for re-absorbing it if the write fails.
  AggregationDelta takeDelta() {
    final d = delta;
    delta = AggregationDelta();
    return d;
  }

  /// Canonical chord id: modifiers in fixed order, then the key.
  /// Ordering is fixed so `Ctrl+Shift+KeyS` never also appears as
  /// `Shift+Ctrl+KeyS`.
  static String _composeChord(Set<String> modifiers, String keyId) {
    const order = ['Ctrl', 'Alt', 'Shift', 'Meta'];
    final parts = order.where(modifiers.contains).toList();
    return '${parts.join('+')}+$keyId';
  }
}
