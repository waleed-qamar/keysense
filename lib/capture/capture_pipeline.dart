import '../core/clock.dart';
import '../domain/tracking.dart';
import 'aggregation_buffer.dart';
import 'key_normalizer.dart';
import 'raw_record.dart';
import 'repeat_collapser.dart';
import 'sessionizer.dart';

/// Wires the capture stages together and consumes batches drained from the
/// native ring buffer (TDD §5).
///
/// Everything below the FFI boundary lives here and is pure Dart, so any
/// scenario — a lock mid-session, a hook re-arm, a held Backspace in an
/// excluded application — is expressible as a list of [RawRecord] and testable
/// without Windows.
class CapturePipeline {
  CapturePipeline({
    required this.buffer,
    required this.sessionizer,
    required this.wallClock,
    required this.wallClockOffsetMs,
    KeyNormalizer? normalizer,
    RepeatCollapser? collapser,
    this.isApplicationExcluded,
    this.includeInjected = false,
  })  : _normalizer = normalizer ?? const KeyNormalizer(),
        _collapser = collapser ?? RepeatCollapser();

  final AggregationBuffer buffer;
  final Sessionizer sessionizer;
  final WallClock wallClock;
  final KeyNormalizer _normalizer;
  final RepeatCollapser _collapser;

  /// Converts monotonic record timestamps to UTC epoch ms for date bucketing.
  /// Re-established on resume from suspend (TDD §4.9).
  int wallClockOffsetMs;

  /// Resolves whether the application in a given native slot is excluded.
  final bool Function(int slot)? isApplicationExcluded;

  /// Test-only override of the injected-event filter (PRD §11.4).
  final bool includeInjected;

  TrackingMode _mode = TrackingMode.standard;

  int _generation = 0;
  int _droppedDuplicates = 0;
  int _droppedInjected = 0;
  int _droppedExcluded = 0;
  bool _foregroundExcluded = false;

  int get droppedDuplicates => _droppedDuplicates;
  int get droppedInjected => _droppedInjected;
  int get droppedExcluded => _droppedExcluded;
  bool get isForegroundExcluded => _foregroundExcluded;
  TrackingMode get mode => _mode;

  set mode(TrackingMode value) {
    if (_mode == value) return;
    final wasPaused = _mode == TrackingMode.paused;
    _mode = value;
    sessionizer.attributeApplications = value.attributesApplications;

    if (value == TrackingMode.paused) {
      sessionizer.close(SessionCloseReason.pause, sessionizer.lastPressMs);
      _collapser.reset();
    } else if (wasPaused) {
      _collapser.reset();
    }
  }

  void process(Iterable<RawRecord> records) {
    for (final r in records) {
      // Duplicate suppression across a hook re-arm: during the overlap both
      // the old and new hooks are briefly in the chain, so the same keystroke
      // can arrive twice. The older generation loses, deterministically.
      if (r.generation < _generation) {
        _droppedDuplicates++;
        continue;
      }
      if (r.generation > _generation) {
        _generation = r.generation;
        // The key-ups that would have cleared held state went to the outgoing
        // hook, so held state cannot be trusted across the boundary.
        _collapser.reset();
      }

      switch (r.type) {
        case RecordType.key:
          _handleKey(r);
        case RecordType.foreground:
          _handleForeground(r);
        case RecordType.lifecycle:
          _handleLifecycle(r);
        case RecordType.hookState:
          break; // surfaced by the host, not the pipeline
      }
    }
  }

  void _handleKey(RawRecord r) {
    if (!_mode.collectsAnything) return;

    if (r.isInjected && !includeInjected) {
      _droppedInjected++;
      return;
    }

    final keyId = _normalizer.normalize(
      virtualKey: r.virtualKey,
      scanCode: r.scanCode,
      extended: r.isExtended,
    );
    final chordToken = KeyNormalizer.chordToken(keyId);

    if (r.isKeyUp) {
      final release = _collapser.onKeyUp(
        keyId: keyId,
        timestampMs: r.timestampMs,
        chordToken: chordToken,
      );
      // A release is still recorded while excluded only if its press was — but
      // an excluded press never reached the collapser, so this cannot leak.
      if (release != null && !_foregroundExcluded) {
        sessionizer.onRelease(release);
      }
      return;
    }

    // Excluded applications are dropped before any state is touched, so no
    // trace of them reaches the collapser, the session, or the totals.
    if (_foregroundExcluded) {
      _droppedExcluded++;
      return;
    }

    final press = _collapser.onKeyDown(
      keyId: keyId,
      category: _normalizer.categorize(keyId),
      timestampMs: r.timestampMs,
      chordToken: chordToken,
    );
    if (press == null) return; // auto-repeat

    sessionizer.onPress(
      press,
      localHour: wallClock.hourOf(r.timestampMs + wallClockOffsetMs),
    );
  }

  void _handleForeground(RawRecord r) {
    _foregroundExcluded = isApplicationExcluded?.call(r.appSlot) ?? false;
    // Modifiers held while switching windows frequently lose their key-up.
    _collapser.reset();
    sessionizer.onForegroundChanged(
      _foregroundExcluded ? null : r.appSlot,
      r.timestampMs,
    );
  }

  void _handleLifecycle(RawRecord r) {
    final reason = r.lifecycleReason;
    if (reason.closesSession) {
      sessionizer.close(
        switch (reason) {
          LifecycleReason.lock => SessionCloseReason.lock,
          LifecycleReason.suspend => SessionCloseReason.suspend,
          LifecycleReason.logoff ||
          LifecycleReason.shutdown =>
            SessionCloseReason.shutdown,
          _ => SessionCloseReason.idle,
        },
        r.timestampMs,
      );
      _collapser.reset();
    }
  }

  /// 1 Hz tick: drives idle detection and stale held-key expiry.
  void tick(int nowMs) {
    _collapser.expireStale(nowMs);
    sessionizer.tick(nowMs);
  }

  /// Called on resume from suspend, when the monotonic-to-wall mapping must be
  /// re-established.
  void reanchorWallClock(int offsetMs) {
    wallClockOffsetMs = offsetMs;
    _collapser.reset();
  }
}
