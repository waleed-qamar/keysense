import '../domain/tracking.dart';
import 'active_time_accumulator.dart';
import 'aggregation_buffer.dart';
import 'repeat_collapser.dart';

/// A session handed to persistence when it closes.
class ClosedSession {
  ClosedSession({
    required this.startedAtMs,
    required this.endedAtMs,
    required this.reason,
    required this.segments,
    required this.totalPresses,
    required this.characterLikePresses,
    required this.correctionPresses,
    required this.activeTypingMs,
  });

  final int startedAtMs;
  final int endedAtMs;
  final SessionCloseReason reason;
  final List<SegmentCounters> segments;
  final int totalPresses;
  final int characterLikePresses;
  final int correctionPresses;
  final int activeTypingMs;

  int get wallClockMs => endedAtMs - startedAtMs;
}

/// Groups continuous keyboard activity into sessions (PRD §10, TDD §5.5).
///
/// Two rules here are easy to get wrong and both are load-bearing:
///
/// 1. **Sessions span applications.** Switching apps closes the current
///    *segment*, never the session, so `Word → Browser → Word` is one session
///    with three segments rather than three fragments.
/// 2. **An idle-closed session ends at the last press**, not at the moment the
///    timeout expired. Ending at expiry would inflate every single session by
///    exactly the idle timeout — two minutes by default.
class Sessionizer {
  Sessionizer({
    required this.buffer,
    required this.onSessionClosed,
    this.idleTimeoutMs = 120000,
    ActiveTimeAccumulator? activeTime,
  }) : _activeTime = activeTime ?? ActiveTimeAccumulator();

  final AggregationBuffer buffer;
  final void Function(ClosedSession) onSessionClosed;

  int idleTimeoutMs;

  final ActiveTimeAccumulator _activeTime;

  int? _sessionStartedAtMs;
  int _lastPressMs = 0;
  int? _currentAppSlot;
  bool _attributeApplications = true;

  final List<SegmentCounters> _segments = [];

  int _totalPresses = 0;
  int _characterLikePresses = 0;
  int _correctionPresses = 0;
  int _activeMsAtSessionStart = 0;

  bool get hasActiveSession => _sessionStartedAtMs != null;
  int? get sessionStartedAtMs => _sessionStartedAtMs;
  int get lastPressMs => _lastPressMs;
  int? get currentApplicationSlot => _currentAppSlot;

  /// Live view for the Live Session screen, without touching the database.
  int get sessionPresses => _totalPresses;
  int get sessionCharacterLikePresses => _characterLikePresses;
  int get sessionCorrectionPresses => _correctionPresses;
  int get sessionActiveMs => _activeTime.activeMs - _activeMsAtSessionStart;

  set attributeApplications(bool value) => _attributeApplications = value;

  void onPress(KeyPress press, {required int localHour}) {
    if (_sessionStartedAtMs == null) _openSession(press.timestampMs);

    if (buffer.segment == null) {
      buffer.openSegment(
        applicationSlot: _attributeApplications ? _currentAppSlot : null,
        startedAtMs: press.timestampMs,
      );
    }

    final before = _activeTime.activeMs;
    _activeTime.record(press.timestampMs);
    buffer.addActiveMs(_activeTime.activeMs - before);

    buffer.recordPress(press, localHour: localHour);

    _totalPresses++;
    if (press.category.isCharacterLike) _characterLikePresses++;
    if (press.category.isCorrection) _correctionPresses++;
    _lastPressMs = press.timestampMs;
  }

  void onRelease(KeyRelease release) => buffer.recordRelease(release);

  /// A foreground change closes the current segment but leaves the session
  /// open. The next press opens a segment for the new application.
  void onForegroundChanged(int? appSlot, int nowMs) {
    if (appSlot == _currentAppSlot) return;
    _closeSegment(nowMs);
    _currentAppSlot = appSlot;
  }

  /// Drives idle detection. Must be called on a timer rather than from event
  /// handlers, because the defining condition is the *absence* of events.
  void tick(int nowMs) {
    if (_sessionStartedAtMs == null) return;
    if (nowMs - _lastPressMs >= idleTimeoutMs) {
      close(SessionCloseReason.idle, _lastPressMs);
    }
  }

  /// Closes the session for a non-idle reason. [atMs] defaults to now.
  void close(SessionCloseReason reason, int atMs) {
    if (_sessionStartedAtMs == null) return;

    _closeSegment(atMs);

    final closed = ClosedSession(
      startedAtMs: _sessionStartedAtMs!,
      endedAtMs: atMs,
      reason: reason,
      segments: List.of(_segments),
      totalPresses: _totalPresses,
      characterLikePresses: _characterLikePresses,
      correctionPresses: _correctionPresses,
      activeTypingMs: _activeTime.activeMs - _activeMsAtSessionStart,
    );

    _sessionStartedAtMs = null;
    _segments.clear();
    _totalPresses = 0;
    _characterLikePresses = 0;
    _correctionPresses = 0;
    _activeMsAtSessionStart = _activeTime.activeMs;
    _activeTime.breakBurst();

    onSessionClosed(closed);
  }

  void _openSession(int atMs) {
    _sessionStartedAtMs = atMs;
    _lastPressMs = atMs;
    _activeMsAtSessionStart = _activeTime.activeMs;
    _activeTime.breakBurst();
  }

  void _closeSegment(int atMs) {
    final seg = buffer.closeSegment(atMs);
    if (seg != null) _segments.add(seg);
  }
}
