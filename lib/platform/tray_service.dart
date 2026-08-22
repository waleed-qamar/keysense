import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:tray_manager/tray_manager.dart';

import '../core/app_log.dart';
import '../domain/tracking.dart';

/// Windows system tray presence.
///
/// The tray icon is the product's always-visible answer to "is this recording
/// right now?", so its three states differ by glyph as well as by colour — a
/// filled dot, pause bars, and an exclamation. Colour alone is not enough at
/// 16px on an unknown taskbar background.
class TrayService with TrayListener {
  TrayService({
    required this.onShowWindow,
    required this.onSetMode,
    required this.onExit,
  });

  final void Function() onShowWindow;
  final void Function(TrackingMode) onSetMode;
  final Future<void> Function() onExit;

  TrackingHealth _health = TrackingHealth.starting;
  TrackingMode _mode = TrackingMode.standard;
  bool _started = false;
  int _failures = 0;
  Timer? _retryTimer;

  /// True only while an icon is believed to be in the notification area.
  ///
  /// The window's close button is only allowed to hide the app while this
  /// holds — hiding with no tray icon would strand a running process the user
  /// cannot reach.
  bool get isAvailable => _started;

  /// Notified whenever availability changes, so the host can gate hide-on-close.
  void Function(bool available)? onAvailabilityChanged;

  /// Absolute path to the bundled icon directory.
  ///
  /// tray_manager passes this straight to `LoadImage`, which resolves relative
  /// paths against the *current working directory* — and when Windows launches
  /// the app from a Start Menu shortcut or the per-user Run key, that is
  /// System32, not the install folder. Resolving from the executable is the
  /// only form that works once the app is installed.
  static String get _iconDir => p.join(
        p.dirname(Platform.resolvedExecutable),
        'data',
        'flutter_assets',
        'assets',
        'icons',
      );

  Future<void> start() async {
    if (_started || !Platform.isWindows) return;
    if (!Platform.isWindows) return;

    // Verify the icon exists before asking the shell to load it. tray_manager
    // hands the path to LoadImage and reports nothing when that fails, so a
    // missing file otherwise produces a silently absent icon.
    final iconPath = p.join(_iconDir, 'tray_tracking.ico');
    if (!File(iconPath).existsSync()) {
      AppLog.write('tray: icon missing at $iconPath');
      _scheduleRetry();
      return;
    }

    try {
      trayManager.addListener(this);
      await _applyIcon();
      await _rebuildMenu();
      _started = true;
      _failures = 0;
      AppLog.write('tray: icon created');
      onAvailabilityChanged?.call(true);
    } catch (e, st) {
      trayManager.removeListener(this);
      AppLog.error('tray.start', e, st);
      _scheduleRetry();
    }
  }

  /// Re-creates the icon after Explorer restarts.
  ///
  /// Windows destroys every notification-area icon when the shell restarts and
  /// broadcasts TaskbarCreated; an application that ignores it loses its icon
  /// permanently. This is the most common cause of a tray icon "disappearing".
  Future<void> recreate() async {
    AppLog.write('tray: taskbar recreated, re-adding icon');
    _started = false;
    try {
      trayManager.removeListener(this);
      await trayManager.destroy();
    } catch (_) {
      // The icon is already gone; destroying it is best-effort.
    }
    await start();
  }

  void _scheduleRetry() {
    _failures++;
    onAvailabilityChanged?.call(false);
    if (_failures > 5) {
      AppLog.write('tray: giving up after $_failures attempts');
      return;
    }
    final delay = Duration(seconds: 2 << (_failures - 1).clamp(0, 4));
    AppLog.write('tray: retrying in ${delay.inSeconds}s');
    _retryTimer?.cancel();
    _retryTimer = Timer(delay, start);
  }

  Future<void> dispose() async {
    _retryTimer?.cancel();
    if (!_started) return;
    trayManager.removeListener(this);
    await trayManager.destroy();
    _started = false;
    onAvailabilityChanged?.call(false);
  }

  /// Pushes the current tracking state to the icon and menu.
  Future<void> update({
    required TrackingHealth health,
    required TrackingMode mode,
  }) async {
    if (!_started) return;
    if (health == _health && mode == _mode) return;
    _health = health;
    _mode = mode;
    try {
      await _applyIcon();
      await _rebuildMenu();
    } catch (e, st) {
      // The icon vanished under us — most likely a shell restart we did not
      // see. Rebuild rather than leaving a stale or absent icon.
      AppLog.error('tray.update', e, st);
      unawaited(recreate());
    }
  }

  Future<void> _applyIcon() async {
    final name = switch (_health) {
      TrackingHealth.error => 'tray_error',
      TrackingHealth.paused => 'tray_paused',
      _ => 'tray_tracking',
    };
    await trayManager.setIcon(p.join(_iconDir, '$name.ico'));
    await trayManager.setToolTip('KeySense — ${_statusLabel()}');
  }

  String _statusLabel() => switch (_health) {
        TrackingHealth.error => 'tracking error',
        TrackingHealth.paused => 'paused',
        TrackingHealth.starting => 'starting',
        TrackingHealth.active => switch (_mode) {
            TrackingMode.private => 'tracking (private mode)',
            _ => 'tracking',
          },
      };

  Future<void> _rebuildMenu() async {
    final paused = _mode == TrackingMode.paused;
    await trayManager.setContextMenu(Menu(items: [
      MenuItem(key: 'open', label: 'Open KeySense'),
      MenuItem.separator(),
      // Status is a disabled item rather than a tooltip so the state is
      // readable without hovering the icon.
      MenuItem(key: 'status', label: _statusLabel(), disabled: true),
      MenuItem(
        key: paused ? 'resume' : 'pause',
        label: paused ? 'Resume tracking' : 'Pause tracking',
      ),
      MenuItem.checkbox(
        key: 'private',
        label: 'Private mode',
        checked: _mode == TrackingMode.private,
      ),
      MenuItem.separator(),
      MenuItem(key: 'exit', label: 'Exit'),
    ]));
  }

  @override
  void onTrayIconMouseDown() => onShowWindow();

  @override
  void onTrayIconMouseUp() {
    // No-op: the click is handled on mouse-down. Declared so the listener
    // contract is explicit rather than relying on the default.
  }

  @override
  void onTrayIconRightMouseDown() => trayManager.popUpContextMenu();

  @override
  void onTrayIconRightMouseUp() => trayManager.popUpContextMenu();

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'open':
        onShowWindow();
      case 'pause':
        onSetMode(TrackingMode.paused);
      case 'resume':
        onSetMode(TrackingMode.standard);
      case 'private':
        onSetMode(_mode == TrackingMode.private
            ? TrackingMode.standard
            : TrackingMode.private);
      case 'exit':
        onExit();
    }
  }
}
