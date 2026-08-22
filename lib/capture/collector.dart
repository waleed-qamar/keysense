import 'dart:async';

import 'package:keysense_win32/keysense_win32.dart';

import '../core/clock.dart';
import '../data/settings_repository.dart';
import '../data/statistics_writer.dart';
import '../domain/metrics.dart';
import '../domain/tracking.dart';
import 'aggregation_buffer.dart';
import 'capture_pipeline.dart';
import 'raw_record.dart';
import 'sessionizer.dart';

/// Near-real-time view of the current session, pushed to the UI once per
/// second without touching the database.
class LiveSnapshot {
  const LiveSnapshot({
    required this.health,
    required this.mode,
    required this.hasSession,
    required this.sessionElapsedMs,
    required this.activeTypingMs,
    required this.presses,
    required this.characterLikePresses,
    required this.correctionPresses,
    required this.applicationPath,
    required this.applicationName,
    required this.recentBuckets,
  });

  final TrackingHealth health;
  final TrackingMode mode;
  final bool hasSession;
  final int sessionElapsedMs;
  final int activeTypingMs;
  final int presses;
  final int characterLikePresses;
  final int correctionPresses;
  final String? applicationPath;
  final String? applicationName;

  /// Ten-second buckets covering the last five minutes, for the live strip.
  final List<int> recentBuckets;

  double? get estimatedWpm => Metrics.estimatedWpm(
        characterLikePresses: characterLikePresses,
        activeTypingMs: activeTypingMs,
      );

  double get correctionRatio => Metrics.correctionRatio(
        correctionPresses: correctionPresses,
        characterLikePresses: characterLikePresses,
      );

  double get estimatedWords => Metrics.estimatedWords(characterLikePresses);

  static const LiveSnapshot idle = LiveSnapshot(
    health: TrackingHealth.starting,
    mode: TrackingMode.standard,
    hasSession: false,
    sessionElapsedMs: 0,
    activeTypingMs: 0,
    presses: 0,
    characterLikePresses: 0,
    correctionPresses: 0,
    applicationPath: null,
    applicationName: null,
    recentBuckets: [],
  );
}

/// Hosts the capture pipeline: drains the native ring buffer, feeds the
/// pipeline, flushes aggregates, and publishes live state.
///
/// **Threading note (deviation from TDD §7.1, deliberate).** The TDD specified
/// a dedicated collector isolate. In practice the per-tick work is a bounded
/// memcpy plus a handful of map increments — microseconds — so a separate
/// isolate buys nothing but message-passing machinery. What genuinely must not
/// block the UI is SQLite, and that runs on its own isolate via drift's
/// `createInBackground`. The responsiveness property is preserved; the
/// complexity is not.
class Collector {
  Collector({
    required this.native,
    required this.writer,
    required this.settings,
    WallClock? wallClock,
    this.drainInterval = const Duration(milliseconds: 100),
    this.tickInterval = const Duration(seconds: 1),
    this.flushInterval = const Duration(seconds: 5),
  }) : _wallClock = wallClock ?? const SystemWallClock();

  final KeySenseNative native;
  final StatisticsWriter writer;
  final SettingsRepository settings;
  final WallClock _wallClock;

  /// Invoked when Explorer rebuilds the taskbar. The host must re-add the tray
  /// icon; Windows destroyed it and will not restore it.
  void Function()? onTaskbarRecreated;

  final Duration drainInterval;
  final Duration tickInterval;
  final Duration flushInterval;

  late final AggregationBuffer _buffer;
  late final Sessionizer _sessionizer;
  late final CapturePipeline _pipeline;

  Timer? _drainTimer;
  Timer? _tickTimer;
  Timer? _flushTimer;

  final _liveController = StreamController<LiveSnapshot>.broadcast();
  Stream<LiveSnapshot> get live => _liveController.stream;

  TrackingHealth _health = TrackingHealth.starting;
  TrackingHealth get health => _health;

  int _wallClockOffsetMs = 0;
  int _startFailures = 0;
  Timer? _retryTimer;

  /// Sessions closed but not yet written. Kept in order so a persistence
  /// failure delays rather than loses them.
  final List<ClosedSession> _pendingSessions = [];

  /// Deltas from a failed flush, carried into the next attempt (TDD §5.7).
  AggregationDelta? _retainedDelta;
  static const int _maxRetainedEntries = 200000;
  bool _databaseDegraded = false;
  int _databaseErrors = 0;

  /// Native app slot -> executable path, cached because slots are stable for
  /// the process lifetime.
  final Map<int, String> _slotPaths = {};
  final Map<int, int> _slotToApplicationId = {};
  Set<String> _excludedPaths = {};

  int? _currentSlot;

  /// Ten-second buckets for the live strip.
  final List<int> _recentBuckets = List.filled(30, 0);
  int _bucketCursor = 0;
  int _lastBucketRollMs = 0;

  bool get isDatabaseDegraded => _databaseDegraded;
  int get databaseErrors => _databaseErrors;
  String? get currentApplicationPath =>
      _currentSlot == null ? null : _slotPaths[_currentSlot];

  Future<void> initialize() async {
    _buffer = AggregationBuffer();
    _sessionizer = Sessionizer(
      buffer: _buffer,
      idleTimeoutMs: await settings.idleTimeout().then((d) => d.inMilliseconds),
      onSessionClosed: _onSessionClosed,
    );
    _pipeline = CapturePipeline(
      buffer: _buffer,
      sessionizer: _sessionizer,
      wallClock: _wallClock,
      wallClockOffsetMs: 0,
      isApplicationExcluded: _isSlotExcluded,
    );

    _excludedPaths = await settings.excludedPaths();
    _pipeline.mode = await settings.trackingMode();

    await writer.closeOrphanedSessions();
    _reanchorClock();
  }

  /// Starts capture. Safe to call repeatedly.
  Future<void> start() async {
    if (_pipeline.mode == TrackingMode.paused) {
      _setHealth(TrackingHealth.paused);
      _startTimers();
      return;
    }

    final rc = native.start();
    if (rc != 0) {
      _startFailures++;
      _setHealth(TrackingHealth.error);
      _scheduleRetry();
      return;
    }

    _startFailures = 0;
    _reanchorClock();
    _setHealth(TrackingHealth.active);
    _startTimers();
  }

  Future<void> stop({bool flush = true}) async {
    _drainTimer?.cancel();
    _tickTimer?.cancel();
    _flushTimer?.cancel();
    _retryTimer?.cancel();

    _sessionizer.close(SessionCloseReason.exit, _nowMonotonicMs());
    if (flush) await _flush(force: true);

    native.stop();
    _setHealth(TrackingHealth.paused);
  }

  Future<void> setMode(TrackingMode mode) async {
    _pipeline.mode = mode;
    await settings.setTrackingMode(mode);

    if (mode == TrackingMode.paused) {
      await _flush(force: true);
      native.stop();
      _setHealth(TrackingHealth.paused);
    } else if (_health == TrackingHealth.paused) {
      await start();
    } else {
      _emitLive();
    }
  }

  Future<void> setIdleTimeout(Duration d) async {
    _sessionizer.idleTimeoutMs = d.inMilliseconds;
    await settings.setIdleTimeout(d);
  }

  Future<void> setExcludedPaths(Set<String> paths) async {
    _excludedPaths = paths;
    await settings.setExcludedPaths(paths);
  }

  /// Forces a durability flush — used at app exit and before suspend.
  Future<void> flushNow() => _flush(force: true);

  void dispose() {
    _drainTimer?.cancel();
    _tickTimer?.cancel();
    _flushTimer?.cancel();
    _retryTimer?.cancel();
    _liveController.close();
  }

  // ---------------------------------------------------------------- internals

  void _startTimers() {
    _drainTimer?.cancel();
    _tickTimer?.cancel();
    _flushTimer?.cancel();

    _drainTimer = Timer.periodic(drainInterval, (_) => _drain());
    _tickTimer = Timer.periodic(tickInterval, (_) => _tick());
    _flushTimer = Timer.periodic(flushInterval, (_) => _flush());
  }

  void _scheduleRetry() {
    // Exponential backoff capped at 60s (TDD §8.1). The app never silently
    // appears to be tracking while it is not.
    final delayMs = (1000 * (1 << (_startFailures - 1).clamp(0, 6)))
        .clamp(1000, 60000);
    _retryTimer?.cancel();
    _retryTimer = Timer(Duration(milliseconds: delayMs), start);
    _emitLive();
  }

  void _reanchorClock() {
    final monotonic = native.ticksToMs(native.qpcNow());
    _wallClockOffsetMs = DateTime.now().millisecondsSinceEpoch - monotonic;
  }

  int _nowMonotonicMs() => native.ticksToMs(native.qpcNow());

  void _drain() {
    final drained = native.drain();
    if (drained.isEmpty) return;

    final records = <RawRecord>[];
    for (final d in drained) {
      final type = RecordType.fromCode(d.type);

      if (type == RecordType.foreground) {
        _resolveSlot(d.a);
        _currentSlot = d.a;
      } else if (type == RecordType.lifecycle) {
        final reason = LifecycleReason.fromCode(d.a);
        if (reason == LifecycleReason.resume) _reanchorClock();
        if (reason == LifecycleReason.taskbarCreated) {
          onTaskbarRecreated?.call();
        }
      } else if (type == RecordType.key && d.flags & RecordFlags.keyUp == 0) {
        _recordBucket();
      }

      records.add(RawRecord(
        type: type,
        timestampMs: d.timestampMs,
        generation: d.generation,
        flags: d.flags,
        a: d.a,
        b: d.b,
      ));
    }

    _pipeline.process(records);

    // A suspend record means the machine is going to sleep and the capture
    // thread is blocked waiting for us. Flush, then release it.
    final suspending = drained.any((d) =>
        d.type == 2 &&
        (LifecycleReason.fromCode(d.a) == LifecycleReason.suspend ||
            LifecycleReason.fromCode(d.a) == LifecycleReason.shutdown ||
            LifecycleReason.fromCode(d.a) == LifecycleReason.logoff));
    if (suspending) {
      _flush(force: true).whenComplete(native.ackFlush);
    }
  }

  void _tick() {
    _pipeline.tick(_nowMonotonicMs());
    _rollBucketsIfNeeded();
    _emitLive();
  }

  void _recordBucket() {
    _rollBucketsIfNeeded();
    _recentBuckets[_bucketCursor]++;
  }

  void _rollBucketsIfNeeded() {
    final now = _nowMonotonicMs();
    if (_lastBucketRollMs == 0) {
      _lastBucketRollMs = now;
      return;
    }
    var elapsed = now - _lastBucketRollMs;
    while (elapsed >= 10000) {
      _bucketCursor = (_bucketCursor + 1) % _recentBuckets.length;
      _recentBuckets[_bucketCursor] = 0;
      _lastBucketRollMs += 10000;
      elapsed -= 10000;
    }
  }

  bool _isSlotExcluded(int slot) {
    final path = _slotPaths[slot] ?? _resolveSlot(slot);
    if (path == null) return false;
    final lower = path.toLowerCase();
    return _excludedPaths.any((e) => lower == e.toLowerCase());
  }

  String? _resolveSlot(int slot) {
    if (slot == 0) return null;
    final cached = _slotPaths[slot];
    if (cached != null) return cached;
    final path = native.appPath(slot);
    if (path != null) _slotPaths[slot] = path;
    return path;
  }

  void _onSessionClosed(ClosedSession session) {
    if (session.totalPresses == 0) return;
    _pendingSessions.add(session);
  }

  Future<void> _flush({bool force = false}) async {
    final delta = _buffer.takeDelta();
    final retained = _retainedDelta;
    if (retained != null) {
      retained.absorb(delta);
      _retainedDelta = null;
    }
    final toWrite = retained ?? delta;

    final sessions = List.of(_pendingSessions);
    _pendingSessions.clear();

    if (toWrite.isEmpty && sessions.isEmpty) return;

    final dateKey = _wallClock.dateKey(DateTime.now().millisecondsSinceEpoch);

    try {
      if (!toWrite.isEmpty) {
        await writer.flush(
          delta: toWrite,
          dateKey: dateKey,
          resolveApplicationId: _applicationIdForSlot,
        );
      }
      for (final s in sessions) {
        await writer.persistSession(
          s,
          dateKey: _wallClock.dateKey(s.startedAtMs + _wallClockOffsetMs),
          resolveApplicationId: _applicationIdForSlot,
        );
      }
      if (_databaseDegraded) {
        _databaseDegraded = false;
        _emitLive();
      }
    } catch (_) {
      _databaseErrors++;
      // Carry the deltas forward rather than losing them; bounded so a
      // persistent failure cannot exhaust memory.
      if (toWrite.entryCount <= _maxRetainedEntries) {
        _retainedDelta = toWrite;
      } else {
        _databaseDegraded = true;
      }
      _pendingSessions.insertAll(0, sessions);
      _databaseDegraded = true;
      _emitLive();
    }
  }

  Future<int?> _applicationIdForSlot(int slot) async {
    final cached = _slotToApplicationId[slot];
    if (cached != null) return cached;

    final path = _resolveSlot(slot);
    if (path == null) return null;

    final name = path.split(r'\').last;
    final id = await writer.upsertApplication(
      executablePath: path,
      processName: name,
      displayName: _displayNameFor(name),
      nowMs: DateTime.now().millisecondsSinceEpoch,
    );
    _slotToApplicationId[slot] = id;
    return id;
  }

  static String _displayNameFor(String processName) {
    final base = processName.toLowerCase().endsWith('.exe')
        ? processName.substring(0, processName.length - 4)
        : processName;
    if (base.isEmpty) return processName;
    return base[0].toUpperCase() + base.substring(1);
  }

  void _setHealth(TrackingHealth h) {
    _health = h;
    _emitLive();
  }

  void _emitLive() {
    if (_liveController.isClosed) return;

    final path = currentApplicationPath;
    _liveController.add(LiveSnapshot(
      health: _health,
      mode: _pipeline.mode,
      hasSession: _sessionizer.hasActiveSession,
      sessionElapsedMs: _sessionizer.hasActiveSession
          ? _nowMonotonicMs() - _sessionizer.sessionStartedAtMs!
          : 0,
      activeTypingMs: _sessionizer.sessionActiveMs,
      presses: _sessionizer.sessionPresses,
      characterLikePresses: _sessionizer.sessionCharacterLikePresses,
      correctionPresses: _sessionizer.sessionCorrectionPresses,
      applicationPath: path,
      applicationName:
          path == null ? null : _displayNameFor(path.split(r'\').last),
      recentBuckets: _orderedBuckets(),
    ));
  }

  List<int> _orderedBuckets() {
    final out = <int>[];
    for (var i = 1; i <= _recentBuckets.length; i++) {
      out.add(_recentBuckets[(_bucketCursor + i) % _recentBuckets.length]);
    }
    return out;
  }
}
