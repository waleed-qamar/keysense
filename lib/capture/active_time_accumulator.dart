/// Accumulates "active typing time" exactly as defined in PRD §8.4.
///
/// This is the denominator of the product's headline metric, so its definition
/// is fixed and testable rather than incidental:
///
/// * A **burst** is a maximal run of presses where each gap is at most
///   [gapCeilingMs].
/// * Active time is the sum of all within-burst gaps, plus [burstTailMs] for
///   each burst.
/// * Gaps larger than the ceiling contribute nothing — that is idle time.
/// * A single isolated press therefore contributes exactly [burstTailMs].
///
/// It needs no history: two fields are sufficient, which is what lets one
/// instance live on every open segment cheaply.
class ActiveTimeAccumulator {
  ActiveTimeAccumulator({
    this.gapCeilingMs = 5000,
    this.burstTailMs = 1000,
  });

  final int gapCeilingMs;
  final int burstTailMs;

  int _activeMs = 0;
  int? _lastTs;
  int _bursts = 0;

  int get activeMs => _activeMs;
  int get burstCount => _bursts;

  void record(int timestampMs) {
    final last = _lastTs;
    if (last == null || timestampMs - last > gapCeilingMs) {
      _activeMs += burstTailMs;
      _bursts++;
    } else {
      // Guard against non-monotonic input; the pipeline should never produce
      // it, but a negative contribution would silently corrupt every rollup.
      final delta = timestampMs - last;
      if (delta > 0) _activeMs += delta;
    }
    _lastTs = timestampMs;
  }

  /// Ends the current burst without adding time, so the next press starts a
  /// fresh one. Used when a segment or session closes.
  void breakBurst() => _lastTs = null;

  void reset() {
    _activeMs = 0;
    _lastTs = null;
    _bursts = 0;
  }
}
