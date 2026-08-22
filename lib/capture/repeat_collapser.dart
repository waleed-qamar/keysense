import '../domain/key_category.dart';

/// A single physical key depression.
class KeyPress {
  const KeyPress({
    required this.keyId,
    required this.category,
    required this.timestampMs,
    required this.heldModifiers,
  });

  final String keyId;
  final KeyCategory category;
  final int timestampMs;

  /// Canonical modifier tokens held at the moment of the press, e.g.
  /// `{'Ctrl', 'Shift'}`. Empty for an unmodified press.
  final Set<String> heldModifiers;
}

/// Emitted when a key is released, carrying the aggregate of the press.
class KeyRelease {
  const KeyRelease({
    required this.keyId,
    required this.holdMs,
    required this.repeatCount,
  });

  final String keyId;
  final int holdMs;

  /// Auto-repeat events Windows delivered while the key was held. Retained as
  /// an aggregate so nothing analytically interesting is lost by collapsing.
  final int repeatCount;
}

class _DownState {
  _DownState(this.downTs) : lastEventTs = downTs;
  final int downTs;
  int lastEventTs;
  int repeats = 0;
}

/// Collapses Windows auto-repeat into a single press (PRD §9.2, TDD §5.2).
///
/// Windows delivers a held key as a stream of key-down events with no
/// intervening key-up. Counting those would mean holding Backspace for two
/// seconds registers roughly sixty corrections — which would corrupt the
/// correction ratio, the heatmap, WPM, and make arrow-key scrolling look like
/// typing. Every headline metric depends on this class being right.
class RepeatCollapser {
  RepeatCollapser({this.staleHoldTimeoutMs = 30000});

  /// A key still marked down after this long with no further events is assumed
  /// to have had its key-up missed — which happens on focus loss, hook re-arm,
  /// and UAC transitions.
  final int staleHoldTimeoutMs;

  final Map<String, _DownState> _down = {};

  /// Modifier tokens currently held, for chord composition.
  Set<String> get heldModifierTokens => _heldModifiers;
  final Set<String> _heldModifiers = {};

  /// Returns a [KeyPress] for a genuine new depression, or null when the event
  /// is auto-repeat.
  KeyPress? onKeyDown({
    required String keyId,
    required KeyCategory category,
    required int timestampMs,
    required String? chordToken,
  }) {
    final existing = _down[keyId];
    if (existing != null) {
      existing.repeats++;
      existing.lastEventTs = timestampMs;
      return null; // auto-repeat: suppressed
    }

    _down[keyId] = _DownState(timestampMs);
    if (chordToken != null) _heldModifiers.add(chordToken);

    return KeyPress(
      keyId: keyId,
      category: category,
      timestampMs: timestampMs,
      // Snapshot: a modifier does not modify itself.
      heldModifiers: chordToken == null
          ? Set.unmodifiable(_heldModifiers)
          : const <String>{},
    );
  }

  KeyRelease? onKeyUp({
    required String keyId,
    required int timestampMs,
    required String? chordToken,
  }) {
    if (chordToken != null) {
      // Only clear the token when neither the left nor right variant is down.
      final stillDown = _down.keys.any((k) =>
          k != keyId && _chordTokenOf(k) == chordToken && _down.containsKey(k));
      if (!stillDown) _heldModifiers.remove(chordToken);
    }

    final state = _down.remove(keyId);
    if (state == null) return null; // key-up with no matching down

    return KeyRelease(
      keyId: keyId,
      holdMs: timestampMs - state.downTs,
      repeatCount: state.repeats,
    );
  }

  /// Clears keys held implausibly long with no activity. Driven by the 1 Hz
  /// pipeline tick.
  void expireStale(int nowMs) {
    _down.removeWhere((keyId, s) {
      final stale = nowMs - s.lastEventTs > staleHoldTimeoutMs;
      if (stale) {
        final token = _chordTokenOf(keyId);
        if (token != null) _heldModifiers.remove(token);
      }
      return stale;
    });
  }

  /// Drops all held-key state at a discontinuity — hook re-arm, lock, suspend,
  /// or pause. Stale state must never survive one of these, because the key-up
  /// that would have cleared it was delivered to nobody.
  void reset() {
    _down.clear();
    _heldModifiers.clear();
  }

  bool isDown(String keyId) => _down.containsKey(keyId);

  static String? _chordTokenOf(String keyId) => switch (keyId) {
        'ControlLeft' || 'ControlRight' => 'Ctrl',
        'ShiftLeft' || 'ShiftRight' => 'Shift',
        'AltLeft' || 'AltRight' => 'Alt',
        'MetaLeft' || 'MetaRight' => 'Meta',
        _ => null,
      };
}
