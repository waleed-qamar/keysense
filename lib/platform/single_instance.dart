import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart' as w32;

/// Ensures only one KeySense process runs per Windows user session.
///
/// This is a data-integrity guard, not a nicety: two instances would each
/// install a keyboard hook and each write to the database, silently doubling
/// every counter the product reports.
///
/// `package:win32` does not bind the mutex APIs, so they are declared here
/// directly rather than pulling in a dependency for three calls.
class SingleInstance {
  SingleInstance._(this._handle);

  final int _handle;

  /// Session-local rather than machine-global, so fast user switching gives
  /// each signed-in user their own instance.
  static const _mutexName = r'Local\KeySense.SingleInstance';

  /// The Flutter runner's window class and title. The class is shared by every
  /// Flutter Windows app, so both must match.
  static const _windowClass = 'FLUTTER_RUNNER_WIN32_WINDOW';
  static const _windowTitle = 'keysense';

  static const _waitObject0 = 0x00000000;
  static const _waitAbandoned = 0x00000080;

  /// Acquires the instance lock, or returns null if another instance holds it —
  /// in which case that instance's window is brought to the front first.
  ///
  /// Ownership is decided by `WaitForSingleObject`, not by `GetLastError`
  /// after `CreateMutex`. The last-error value is thread-local and the Dart VM
  /// can issue syscalls between two FFI calls, so reading it separately is
  /// unreliable — it silently reported "no existing instance" every time.
  /// Taking the mutex is also race-free, which the create-then-check pattern
  /// is not.
  static SingleInstance? acquire() {
    final name = _mutexName.toNativeUtf16();
    try {
      // bInitialOwner = FALSE: ownership is taken explicitly below.
      final handle = _createMutex(nullptr, 0, name);
      if (handle == 0) return null;

      final wait = _waitForSingleObject(handle, 0);
      // WAIT_ABANDONED means a previous owner died without releasing — the
      // mutex is ours, and the instance that held it is gone.
      if (wait == _waitObject0 || wait == _waitAbandoned) {
        return SingleInstance._(handle);
      }

      _surfaceExistingWindow();
      _closeHandle(handle);
      return null;
    } finally {
      calloc.free(name);
    }
  }

  static void _surfaceExistingWindow() {
    final cls = _windowClass.toNativeUtf16();
    final title = _windowTitle.toNativeUtf16();
    try {
      final found = w32.FindWindow(w32.PCWSTR(cls), w32.PCWSTR(title));
      final hwnd = found.value;
      if (hwnd.address == 0) return;
      // Restore does the useful work; SetForegroundWindow may be refused by the
      // foreground lock, which is fine — the window is visible either way.
      w32.ShowWindow(hwnd, w32.SW_RESTORE);
      w32.SetForegroundWindow(hwnd);
    } finally {
      calloc.free(cls);
      calloc.free(title);
    }
  }

  void release() {
    _releaseMutex(_handle);
    _closeHandle(_handle);
  }
}

final DynamicLibrary _kernel32 = DynamicLibrary.open('kernel32.dll');

final int Function(Pointer, int, Pointer<Utf16>) _createMutex = _kernel32
    .lookupFunction<IntPtr Function(Pointer, Int32, Pointer<Utf16>),
        int Function(Pointer, int, Pointer<Utf16>)>('CreateMutexW');

final int Function(int, int) _waitForSingleObject = _kernel32
    .lookupFunction<Uint32 Function(IntPtr, Uint32), int Function(int, int)>(
        'WaitForSingleObject');

final int Function(int) _closeHandle = _kernel32
    .lookupFunction<Int32 Function(IntPtr), int Function(int)>('CloseHandle');

final int Function(int) _releaseMutex = _kernel32
    .lookupFunction<Int32 Function(IntPtr), int Function(int)>('ReleaseMutex');

/// Exits quietly when another instance is already running.
///
/// The caller must keep the returned lock alive for the process lifetime.
SingleInstance? acquireSingleInstanceOrExit() {
  if (!Platform.isWindows) return null;
  final lock = SingleInstance.acquire();
  if (lock == null) {
    // Another instance is live and has been surfaced. Leave without touching
    // the database or installing a hook.
    exit(0);
  }
  return lock;
}
