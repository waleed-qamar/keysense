import 'dart:ffi';
import 'dart:io' as io;

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

import '../core/app_log.dart';

/// Shows, hides, and closes the application window.
///
/// Implemented with direct Win32 calls rather than through `window_manager`.
/// That plugin crashed with an access violation inside
/// `window_manager_plugin.dll` when restoring the window from the tray: its
/// `setSkipTaskbar` goes through the `ITaskbarList` COM interface and
/// dereferences the pointer without checking that `CoCreateInstance` succeeded.
/// It failed on some machines and not others, which is the worst possible
/// property for the one code path that gets a background app back on screen.
///
/// These calls are the whole of what the app needs, and none of them can fail
/// in a way that takes the process down.
class WindowService {
  WindowService({required this.onExitRequested});

  final Future<void> Function() onExitRequested;

  /// The Flutter runner's window class and title. The class is shared by every
  /// Flutter Windows app, so both must match.
  static const _windowClass = 'FLUTTER_RUNNER_WIN32_WINDOW';
  static const _windowTitle = 'keysense';

  static const int _wmClose = 0x0010;
  static const int _swHide = 0;
  static const int _swShow = 5;
  static const int _swRestore = 9;

  int _cachedHwnd = 0;

  /// Locates the main window, caching the handle.
  ///
  /// Re-resolves if the cached handle is no longer a window, so a stale value
  /// can never make show() silently do nothing.
  int _mainWindow() {
    if (_cachedHwnd != 0 && IsWindow(HWND(Pointer.fromAddress(_cachedHwnd)))) {
      return _cachedHwnd;
    }
    final cls = _windowClass.toNativeUtf16();
    final title = _windowTitle.toNativeUtf16();
    try {
      final found = FindWindow(PCWSTR(cls), PCWSTR(title));
      _cachedHwnd = found.value.address;
      return _cachedHwnd;
    } finally {
      calloc.free(cls);
      calloc.free(title);
    }
  }

  Future<void> show() async {
    if (!io.Platform.isWindows) return;
    final address = _mainWindow();
    if (address == 0) {
      AppLog.write('window: show failed — main window not found');
      return;
    }
    final hwnd = HWND(Pointer.fromAddress(address));

    // Restore first: a window hidden while minimised stays minimised, and
    // SW_SHOW alone would bring back an iconified window that looks like
    // nothing happened.
    ShowWindow(hwnd, IsIconic(hwnd) ? const SHOW_WINDOW_CMD(_swRestore)
                                    : const SHOW_WINDOW_CMD(_swShow));
    BringWindowToTop(hwnd);

    // May be refused by the foreground lock when another app is active. That
    // is a cosmetic loss — the window is already visible — so the result is
    // deliberately ignored rather than retried with focus-stealing tricks.
    SetForegroundWindow(hwnd);
  }

  Future<void> hide() async {
    if (!io.Platform.isWindows) return;
    final address = _mainWindow();
    if (address == 0) return;
    ShowWindow(
        HWND(Pointer.fromAddress(address)), const SHOW_WINDOW_CMD(_swHide));
  }

  /// Quits for real, from the tray's Exit item.
  ///
  /// Flushes first, then posts WM_CLOSE. By that point the hide-on-close flag
  /// has been cleared, so the runner lets the message through and the normal
  /// Flutter shutdown runs — rather than destroying the window underneath the
  /// engine.
  Future<void> exit() async {
    await onExitRequested();

    if (!io.Platform.isWindows) return;
    final address = _mainWindow();
    if (address == 0) {
      // No window to close politely; leave rather than hang in the tray.
      AppLog.write('window: exit could not find the window, exiting directly');
      io.exit(0);
    }
    PostMessage(HWND(Pointer.fromAddress(address)), _wmClose,
        const WPARAM(0), const LPARAM(0));
  }
}
