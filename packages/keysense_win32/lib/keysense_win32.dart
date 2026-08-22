/// Dart bindings for the KeySense native capture layer.
///
/// This is the only place in the product that touches `dart:ffi`. Everything
/// above it consumes plain Dart records, which is what allows the whole capture
/// pipeline to be tested without Windows.
library;

import 'dart:ffi';

import 'package:ffi/ffi.dart';

const String _libName = 'keysense_win32';

/// 32-byte record written by the capture thread. Layout must match
/// `KsRecord` in `keysense_api.h` exactly.
final class KsRecordStruct extends Struct {
  @Uint64()
  external int tsQpc;
  @Uint8()
  external int type;
  @Uint8()
  external int flags;
  @Uint16()
  external int generation;
  @Uint32()
  external int a;
  @Uint32()
  external int b;
  @Uint32()
  external int c;
  @Uint64()
  external int d;
}

final class KsNativeStatsStruct extends Struct {
  @Uint64()
  external int eventsProduced;
  @Uint64()
  external int eventsDropped;
  @Uint32()
  external int generation;
  @Uint32()
  external int hookState;
  @Uint32()
  external int rearmCount;
  @Uint32()
  external int queueDepth;
  @Uint32()
  external int appSlotCount;
  @Uint32()
  external int lifecycleWindowOk;
  @Uint32()
  external int lifecycleLastError;
}

/// Snapshot of native capture health, surfaced in Diagnostics.
class NativeStats {
  const NativeStats({
    required this.eventsProduced,
    required this.eventsDropped,
    required this.generation,
    required this.hookState,
    required this.rearmCount,
    required this.queueDepth,
    required this.appSlotCount,
    required this.lifecycleWindowOk,
    required this.lifecycleLastError,
  });

  final int eventsProduced;
  final int eventsDropped;
  final int generation;
  final int hookState;
  final int rearmCount;
  final int queueDepth;
  final int appSlotCount;

  /// False when the hidden lifecycle window could not be created: no
  /// lock/suspend notifications and no tray recovery after an Explorer restart.
  final bool lifecycleWindowOk;
  final int lifecycleLastError;

  bool get isHealthy => hookState == 1;
  bool get isError => hookState == 2;

  static const NativeStats empty = NativeStats(
    eventsProduced: 0,
    eventsDropped: 0,
    generation: 0,
    hookState: 0,
    rearmCount: 0,
    queueDepth: 0,
    appSlotCount: 0,
    lifecycleWindowOk: false,
    lifecycleLastError: 0,
  );
}

typedef _VoidIntNative = Int32 Function();
typedef _VoidIntDart = int Function();

typedef _DrainNative = Int32 Function(Pointer<KsRecordStruct>, Int32);
typedef _DrainDart = int Function(Pointer<KsRecordStruct>, int);

typedef _AppPathNative = Int32 Function(Uint32, Pointer<Uint16>, Int32);
typedef _AppPathDart = int Function(int, Pointer<Uint16>, int);

typedef _U64Native = Uint64 Function();
typedef _U64Dart = int Function();

typedef _StatsNative = Void Function(Pointer<KsNativeStatsStruct>);
typedef _StatsDart = void Function(Pointer<KsNativeStatsStruct>);

typedef _AckNative = Void Function();
typedef _AckDart = void Function();

typedef _SetIntNative = Int32 Function(Int32);
typedef _SetIntDart = int Function(int);

typedef _VoidSetIntNative = Void Function(Int32);
typedef _VoidSetIntDart = void Function(int);

/// Thin, allocation-conscious wrapper over the native capture thread.
class KeySenseNative {
  KeySenseNative._(DynamicLibrary lib)
      : _start = lib.lookupFunction<_VoidIntNative, _VoidIntDart>('ks_start'),
        _stop = lib.lookupFunction<_VoidIntNative, _VoidIntDart>('ks_stop'),
        _drain = lib.lookupFunction<_DrainNative, _DrainDart>('ks_drain'),
        _appPath =
            lib.lookupFunction<_AppPathNative, _AppPathDart>('ks_app_path'),
        _qpcFrequency =
            lib.lookupFunction<_U64Native, _U64Dart>('ks_qpc_frequency'),
        _qpcNow = lib.lookupFunction<_U64Native, _U64Dart>('ks_qpc_now'),
        _stats = lib.lookupFunction<_StatsNative, _StatsDart>('ks_stats'),
        _ackFlush = lib.lookupFunction<_AckNative, _AckDart>('ks_ack_flush'),
        _setRearm = lib.lookupFunction<_SetIntNative, _SetIntDart>(
            'ks_set_rearm_interval'),
        _setHideOnClose =
            lib.lookupFunction<_VoidSetIntNative, _VoidSetIntDart>(
                'ks_set_hide_on_close');

  factory KeySenseNative.open() =>
      KeySenseNative._(DynamicLibrary.open('$_libName.dll'));

  /// Opens the library already loaded into the process — used when the plugin
  /// DLL is bundled alongside the executable.
  factory KeySenseNative.process() =>
      KeySenseNative._(DynamicLibrary.process());

  /// Opens the library from an explicit path. Used by the soak and smoke
  /// harnesses, which run outside the bundled app.
  factory KeySenseNative.fromPath(String path) =>
      KeySenseNative._(DynamicLibrary.open(path));

  final _VoidIntDart _start;
  final _VoidIntDart _stop;
  final _DrainDart _drain;
  final _AppPathDart _appPath;
  final _U64Dart _qpcFrequency;
  final _U64Dart _qpcNow;
  final _StatsDart _stats;
  final _AckDart _ackFlush;
  final _SetIntDart _setRearm;
  final _VoidSetIntDart _setHideOnClose;

  static const int _drainBatch = 1024;
  static const int _pathCapacity = 1024;

  /// Reused across drains so the hot path performs no per-call allocation.
  Pointer<KsRecordStruct>? _drainBuffer;
  Pointer<KsNativeStatsStruct>? _statsBuffer;
  Pointer<Uint16>? _pathBuffer;

  int? _qpcFrequencyCache;

  /// Starts the capture thread. Returns 0 on success; negative values carry
  /// the Windows error code that caused the hook install to fail.
  int start() => _start();

  int stop() {
    final r = _stop();
    _releaseBuffers();
    return r;
  }

  /// Ticks per second of the monotonic counter.
  int get qpcFrequency => _qpcFrequencyCache ??= _qpcFrequency();

  int qpcNow() => _qpcNow();

  /// Converts raw QPC ticks to milliseconds.
  int ticksToMs(int ticks) => (ticks * 1000) ~/ qpcFrequency;

  /// Drains pending records, converting timestamps to monotonic milliseconds.
  ///
  /// Returns an empty list when nothing is pending, which is the common case
  /// at a 100 ms drain interval.
  List<DrainedRecord> drain() {
    final buffer = _drainBuffer ??= calloc<KsRecordStruct>(_drainBatch);
    final count = _drain(buffer, _drainBatch);
    if (count == 0) return const [];

    final freq = qpcFrequency;
    final out = <DrainedRecord>[];
    for (var i = 0; i < count; i++) {
      final r = buffer[i];
      out.add(DrainedRecord(
        type: r.type,
        flags: r.flags,
        generation: r.generation,
        timestampMs: (r.tsQpc * 1000) ~/ freq,
        a: r.a,
        b: r.b,
      ));
    }
    return out;
  }

  /// Resolves an interned application slot to its executable path, or null if
  /// the slot is unknown.
  String? appPath(int slotId) {
    if (slotId == 0) return null;
    final buffer = _pathBuffer ??= calloc<Uint16>(_pathCapacity);
    final len = _appPath(slotId, buffer, _pathCapacity);
    if (len <= 0) return null;
    return String.fromCharCodes(buffer.asTypedList(len));
  }

  NativeStats stats() {
    final buffer = _statsBuffer ??= calloc<KsNativeStatsStruct>();
    _stats(buffer);
    final s = buffer.ref;
    return NativeStats(
      eventsProduced: s.eventsProduced,
      eventsDropped: s.eventsDropped,
      generation: s.generation,
      hookState: s.hookState,
      rearmCount: s.rearmCount,
      queueDepth: s.queueDepth,
      appSlotCount: s.appSlotCount,
      lifecycleWindowOk: s.lifecycleWindowOk == 1,
      lifecycleLastError: s.lifecycleLastError,
    );
  }

  /// Releases a capture thread blocked before system suspend. Must be called
  /// promptly after a suspend record is processed and flushed.
  void ackFlush() => _ackFlush();

  /// Overrides the hook re-arm interval; 0 disables re-arming. Exposed mainly
  /// so the soak test can exercise re-arm paths far more often than in
  /// production.
  void setRearmInterval(Duration d) => _setRearm(d.inMilliseconds);

  /// Tells the runner whether the window's close button may hide to the tray.
  ///
  /// Enable this only once a tray icon is confirmed present. With no tray
  /// icon, hiding leaves a running process the user cannot reach.
  void setHideOnClose(bool enabled) => _setHideOnClose(enabled ? 1 : 0);

  void _releaseBuffers() {
    final d = _drainBuffer;
    if (d != null) {
      calloc.free(d);
      _drainBuffer = null;
    }
    final s = _statsBuffer;
    if (s != null) {
      calloc.free(s);
      _statsBuffer = null;
    }
    final p = _pathBuffer;
    if (p != null) {
      calloc.free(p);
      _pathBuffer = null;
    }
  }
}

/// A record after FFI decoding, before normalization.
class DrainedRecord {
  const DrainedRecord({
    required this.type,
    required this.flags,
    required this.generation,
    required this.timestampMs,
    required this.a,
    required this.b,
  });

  final int type;
  final int flags;
  final int generation;
  final int timestampMs;
  final int a;
  final int b;
}
