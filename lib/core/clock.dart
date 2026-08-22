/// Time sources for KeySense.
///
/// Two distinct notions of time are used deliberately (TDD §4.9):
///
/// * **Monotonic** time drives every duration. It never moves backwards and is
///   immune to NTP correction, manual clock changes, and DST transitions.
/// * **Wall clock** time labels events for display and date bucketing only.
///
/// Mixing the two is the classic source of negative session durations, so the
/// types are kept separate and durations are never derived from wall time.
library;

/// Monotonically increasing millisecond counter.
///
/// The production implementation is backed by `QueryPerformanceCounter` through
/// the native layer; [DartMonotonicClock] is a portable fallback that is also
/// what the pure-Dart tests use.
abstract interface class MonotonicClock {
  /// Milliseconds since an arbitrary, fixed origin. Only differences are
  /// meaningful.
  int get nowMs;
}

/// Wall-clock time, used exclusively for labelling and local-date bucketing.
abstract interface class WallClock {
  DateTime nowUtc();

  /// Local date of [utcMs] formatted `YYYY-MM-DD`.
  ///
  /// Per PRD §10.3 a `date_key` is assigned at write time from the machine's
  /// local timezone and is never recomputed afterwards, so travelling across
  /// timezones does not rewrite history.
  String dateKey(int utcMs);

  /// Local hour (0-23) of [utcMs], for hourly activity buckets.
  int hourOf(int utcMs);
}

class DartMonotonicClock implements MonotonicClock {
  final Stopwatch _sw = Stopwatch()..start();

  @override
  int get nowMs => _sw.elapsedMilliseconds;
}

class SystemWallClock implements WallClock {
  const SystemWallClock();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();

  @override
  String dateKey(int utcMs) =>
      formatDateKey(DateTime.fromMillisecondsSinceEpoch(utcMs).toLocal());

  @override
  int hourOf(int utcMs) =>
      DateTime.fromMillisecondsSinceEpoch(utcMs).toLocal().hour;

  static String formatDateKey(DateTime local) {
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

/// Manually advanced clock for tests.
///
/// The entire capture pipeline takes its time from injected clocks, which is
/// what makes idle timeouts, burst boundaries, and 30-second hold expiry
/// testable without any real waiting.
class FakeClock implements MonotonicClock, WallClock {
  FakeClock({int monotonicMs = 0, DateTime? wall})
      // ignore: prefer_initializing_formals — private fields, public params
      : _monotonicMs = monotonicMs,
        _wall = wall ?? DateTime.utc(2026, 1, 1, 9);

  int _monotonicMs;
  DateTime _wall;

  @override
  int get nowMs => _monotonicMs;

  @override
  DateTime nowUtc() => _wall;

  @override
  String dateKey(int utcMs) => SystemWallClock.formatDateKey(
      DateTime.fromMillisecondsSinceEpoch(utcMs, isUtc: true));

  @override
  int hourOf(int utcMs) =>
      DateTime.fromMillisecondsSinceEpoch(utcMs, isUtc: true).hour;

  /// Advances both clocks together.
  void advance(Duration d) {
    _monotonicMs += d.inMilliseconds;
    _wall = _wall.add(d);
  }

  /// Moves wall time only, leaving monotonic time untouched — simulates an NTP
  /// correction or a manual clock change. Durations must be unaffected.
  void skewWallClock(Duration d) => _wall = _wall.add(d);
}
