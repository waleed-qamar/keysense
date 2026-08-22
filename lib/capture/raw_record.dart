/// Dart mirror of the 32-byte `KsRecord` written by the native capture thread
/// (TDD §4.7).
///
/// Records arrive from a single-producer ring buffer, so their relative order
/// is authoritative: a [RecordType.foreground] record genuinely precedes the
/// keystrokes attributed to the new application. Nothing downstream needs to
/// reconcile ordering.
library;

enum RecordType {
  key,
  foreground,
  lifecycle,
  hookState;

  static RecordType fromCode(int code) => switch (code) {
        0 => RecordType.key,
        1 => RecordType.foreground,
        2 => RecordType.lifecycle,
        3 => RecordType.hookState,
        _ => throw ArgumentError('unknown record type $code'),
      };
}

/// Reasons the native layer reports a system lifecycle transition.
enum LifecycleReason {
  lock,
  unlock,
  suspend,
  resume,
  logoff,
  shutdown,

  /// Explorer restarted and rebuilt the taskbar. Every tray icon in the system
  /// was destroyed; applications must re-add their own.
  taskbarCreated;

  static LifecycleReason fromCode(int code) => switch (code) {
        0 => LifecycleReason.lock,
        1 => LifecycleReason.unlock,
        2 => LifecycleReason.suspend,
        3 => LifecycleReason.resume,
        4 => LifecycleReason.logoff,
        5 => LifecycleReason.shutdown,
        6 => LifecycleReason.taskbarCreated,
        _ => throw ArgumentError('unknown lifecycle reason $code'),
      };

  /// Whether this transition must close the active session (PRD §10.1).
  bool get closesSession => switch (this) {
        LifecycleReason.lock ||
        LifecycleReason.suspend ||
        LifecycleReason.logoff ||
        LifecycleReason.shutdown =>
          true,
        LifecycleReason.unlock ||
        LifecycleReason.resume ||
        LifecycleReason.taskbarCreated =>
          false,
      };
}

class RecordFlags {
  static const int keyUp = 1 << 0;
  static const int extended = 1 << 1;
  static const int injected = 1 << 2;
  static const int lowerIntegrityInjected = 1 << 3;

  const RecordFlags._();
}

/// One decoded record from the native ring buffer.
class RawRecord {
  const RawRecord({
    required this.type,
    required this.timestampMs,
    required this.generation,
    this.flags = 0,
    this.a = 0,
    this.b = 0,
  });

  final RecordType type;

  /// Monotonic milliseconds, derived from QPC ticks by the FFI layer.
  final int timestampMs;

  /// Hook generation, used to discard duplicates emitted during a re-arm
  /// overlap (TDD §4.4).
  final int generation;

  final int flags;

  /// key: virtual-key code · foreground: app slot id · lifecycle: reason code
  final int a;

  /// key: scan code · foreground: process id · hookState: status code
  final int b;

  bool get isKeyUp => flags & RecordFlags.keyUp != 0;
  bool get isKeyDown => type == RecordType.key && !isKeyUp;
  bool get isExtended => flags & RecordFlags.extended != 0;
  bool get isInjected =>
      flags & (RecordFlags.injected | RecordFlags.lowerIntegrityInjected) != 0;

  int get virtualKey => a;
  int get scanCode => b;
  int get appSlot => a;
  LifecycleReason get lifecycleReason => LifecycleReason.fromCode(a);

  // Convenience constructors for tests. The pipeline consumes lists of these,
  // so every scenario in the test suite is expressible without Windows.

  factory RawRecord.keyDown({
    required int virtualKey,
    required int timestampMs,
    int scanCode = 0,
    bool extended = false,
    bool injected = false,
    int generation = 1,
  }) =>
      RawRecord(
        type: RecordType.key,
        timestampMs: timestampMs,
        generation: generation,
        flags: (extended ? RecordFlags.extended : 0) |
            (injected ? RecordFlags.injected : 0),
        a: virtualKey,
        b: scanCode,
      );

  factory RawRecord.keyUp({
    required int virtualKey,
    required int timestampMs,
    int scanCode = 0,
    bool extended = false,
    int generation = 1,
  }) =>
      RawRecord(
        type: RecordType.key,
        timestampMs: timestampMs,
        generation: generation,
        flags: RecordFlags.keyUp | (extended ? RecordFlags.extended : 0),
        a: virtualKey,
        b: scanCode,
      );

  factory RawRecord.foreground({
    required int slot,
    required int timestampMs,
    int processId = 0,
    int generation = 1,
  }) =>
      RawRecord(
        type: RecordType.foreground,
        timestampMs: timestampMs,
        generation: generation,
        a: slot,
        b: processId,
      );

  factory RawRecord.lifecycle({
    required LifecycleReason reason,
    required int timestampMs,
    int generation = 1,
  }) =>
      RawRecord(
        type: RecordType.lifecycle,
        timestampMs: timestampMs,
        generation: generation,
        a: reason.index,
      );
}
