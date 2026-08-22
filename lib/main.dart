import 'dart:async';
import 'dart:ui' show AppExitResponse, PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/providers.dart';
import 'app/shell.dart';
import 'app/theme.dart';
import 'app/tokens.dart';
import 'core/app_log.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'platform/single_instance.dart';
import 'platform/startup_service.dart';
import 'platform/tray_service.dart';
import 'platform/window_service.dart';

Future<void> main(List<String> args) async {
  // Every failure below used to end as a vanished process with nothing to read.
  // The zone plus the two handlers turn any uncaught error into a log line and,
  // where possible, a visible message.
  runZonedGuarded(() => _run(args), (error, stack) {
    AppLog.error('uncaught (zone)', error, stack);
  });
}

Future<void> _run(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    AppLog.error('flutter', details.exception, details.stack);
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLog.error('uncaught (platform)', error, stack);
    return true; // handled: do not tear the process down
  };

  // Before touching the database or installing a hook: two instances would
  // each capture and each write, silently doubling every counter.
  final instanceLock = acquireSingleInstanceOrExit();

  List<Override> overrides;
  try {
    overrides = await buildOverrides();
  } catch (e, st) {
    // The dependency graph could not be built — most often the native plugin
    // or SQLite failing to load. Show it instead of dying silently, because a
    // blank disappearance is unreportable.
    AppLog.error('buildOverrides', e, st);
    runApp(_StartupFailureApp(error: e, stack: st));
    return;
  }

  // Windows launched us from the Run entry, not the user.
  final launchedAtStartup = args.contains(kStartupFlag);
  AppLog.write('launch: ${launchedAtStartup ? "at sign-in" : "by user"}');

  runApp(ProviderScope(
    overrides: overrides,
    child: KeySenseApp(
      instanceLock: instanceLock,
      launchedAtStartup: launchedAtStartup,
    ),
  ));
}

class KeySenseApp extends ConsumerStatefulWidget {
  const KeySenseApp({
    super.key,
    this.instanceLock,
    this.launchedAtStartup = false,
  });

  final SingleInstance? instanceLock;

  /// True when Windows started the app at sign-in. Such a launch goes straight
  /// to the tray instead of putting a window in front of the user.
  final bool launchedAtStartup;

  @override
  ConsumerState<KeySenseApp> createState() => _KeySenseAppState();
}

class _KeySenseAppState extends ConsumerState<KeySenseApp>
    with WidgetsBindingObserver {
  Timer? _refreshTimer;
  Timer? _heartbeatTimer;
  TrayService? _tray;
  ProviderSubscription<AsyncValue<dynamic>>? _liveSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_bootstrap());
  }

  Future<void> _bootstrap() async {
    try {
      AppLog.write('bootstrap: begin');
      final settings = ref.read(settingsProvider);

      final theme = await settings.themeMode();
      if (mounted) ref.read(themeModeProvider.notifier).state = theme;

      final done = await settings.onboardingComplete();
      if (mounted) ref.read(onboardingCompleteProvider.notifier).state = done;
      AppLog.write('bootstrap: settings loaded (onboarded=$done)');

      await _initPlatform();

      // Repair a startup entry left pointing at a previous install location.
      await AppLog.guard(
          'startup.reconcile', () => ref.read(startupServiceProvider).reconcile());

      // Tracking only starts once onboarding has been completed — nothing is
      // collected before the user explicitly enables it (PRD §12.1).
      if (done) {
        await AppLog.guard(
            'collector.start', () => ref.read(collectorProvider).start());
      }

      _refreshTimer = Timer.periodic(const Duration(seconds: 6), (_) {
        if (!mounted) return;
        ref.read(refreshTickProvider.notifier).state++;
      });

      // Heartbeat. The window can be hidden to the tray, at which point there
      // is nothing on screen to say whether the process is still alive. A line
      // here every half minute distinguishes "running quietly in the tray"
      // from "died shortly after hiding" without anyone opening Task Manager.
      final startedAt = DateTime.now();
      _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (_) {
        if (!mounted) return;
        final live = ref.read(liveSnapshotProvider).valueOrNull;
        final uptime = DateTime.now().difference(startedAt).inSeconds;
        AppLog.write('alive: ${uptime}s uptime, health=${live?.health.name}, '
            'mode=${live?.mode.name}');
      });

      AppLog.write('bootstrap: complete');
    } catch (e, st) {
      // A startup failure must not leave the app half-initialised and silent.
      AppLog.error('bootstrap', e, st);
    }
  }

  Future<void> _initPlatform() async {
    final window = WindowService(onExitRequested: _shutdown);

    // The tray is not essential to capture. Losing it must not stop the app,
    // which is what an unguarded failure here did.
    await AppLog.guard('tray.start', () async {
      final tray = TrayService(
        onShowWindow: window.show,
        onSetMode: (m) => ref.read(collectorProvider).setMode(m),
        onExit: window.exit,
      );

      // The close button may only hide the window while a tray icon actually
      // exists. Without this gate a failed tray leaves a running process with
      // no window and no icon — unreachable except through Task Manager.
      tray.onAvailabilityChanged = (available) {
        ref.read(nativeProvider).setHideOnClose(available);
        AppLog.write('hide-on-close: $available');
      };

      await tray.start();
      _tray = tray;

      // Windows destroys every notification-area icon when Explorer restarts.
      // Re-adding it on the shell's broadcast is what stops the icon vanishing
      // for good.
      ref.read(collectorProvider).onTaskbarRecreated =
          () => unawaited(tray.recreate());

      _liveSub = ref.listenManual(liveSnapshotProvider, (_, next) {
        final live = next.valueOrNull;
        if (live == null) return;
        unawaited(tray.update(health: live.health, mode: live.mode));
      });
    });

    // Launched by the autostart entry, the app comes up in the tray rather
    // than stealing focus at sign-in. Only do this when a tray icon actually
    // exists, or the app would start with no window and no way to reach it.
    await AppLog.guard('startMinimized', () async {
      final wantsHidden = widget.launchedAtStartup ||
          await ref.read(settingsProvider).startMinimized();
      if (!wantsHidden) return;

      if (_tray?.isAvailable ?? false) {
        await window.hide();
        AppLog.write('launch: started hidden in tray');
      } else {
        AppLog.write('launch: tray unavailable, showing window instead');
      }
    });
  }

  /// Flushes and releases everything. Called from the tray's Exit and from a
  /// system-driven exit request.
  Future<void> _shutdown() async {
    AppLog.write('shutdown: begin');
    _heartbeatTimer?.cancel();
    // Stop hiding on close: from here the window really should close.
    try {
      ref.read(nativeProvider).setHideOnClose(false);
    } catch (_) {}
    _refreshTimer?.cancel();
    await AppLog.guard(
        'collector.stop', () => ref.read(collectorProvider).stop());
    await AppLog.guard('tray.dispose', () async => _tray?.dispose());
    widget.instanceLock?.release();
    AppLog.write('shutdown: complete');
  }

  @override
  Future<AppExitResponse> didRequestAppExit() async {
    // The window's close button no longer reaches this point — the runner
    // hides instead. So anything arriving here is a genuine exit: a system
    // shutdown or sign-out. Never cancel it, or Windows logoff would hang.
    await _shutdown();
    return AppExitResponse.exit;
  }

  @override
  void dispose() {
    _liveSub?.close();
    _heartbeatTimer?.cancel();
    _refreshTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(themeModeProvider);
    final platformDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final isDark = switch (mode) {
      'light' => false,
      'dark' => true,
      _ => platformDark,
    };
    final colors = isDark ? KsColors.dark : KsColors.light;

    return MaterialApp(
      title: 'KeySense',
      debugShowCheckedModeBanner: false,
      theme: buildMaterialTheme(colors),
      home: KsTheme(colors: colors, child: const _Bootstrapped()),
    );
  }
}

class _Bootstrapped extends ConsumerWidget {
  const _Bootstrapped();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Onboarding gates the whole app: until it completes, tracking has not
    // started and nothing has been collected.
    final onboarded = ref.watch(onboardingCompleteProvider);
    return onboarded ? const AppShell() : const OnboardingScreen();
  }
}

/// Shown when the app cannot build its dependency graph at all.
///
/// A readable failure is worth far more than a clean exit: this is the screen
/// that turns "it just closes" into a bug report someone can act on.
class _StartupFailureApp extends StatelessWidget {
  const _StartupFailureApp({required this.error, this.stack});

  final Object error;
  final StackTrace? stack;

  @override
  Widget build(BuildContext context) {
    const c = KsColors.dark;
    return MaterialApp(
      title: 'KeySense',
      debugShowCheckedModeBanner: false,
      theme: buildMaterialTheme(c),
      home: Scaffold(
        backgroundColor: c.canvas,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.all(KsSpace.xxl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('KeySense could not start',
                      style: KsType.title.copyWith(color: c.textPrimary)),
                  const SizedBox(height: KsSpace.md),
                  Text(
                    'This is a bug. The details below, and the log file next to '
                    'them, are what is needed to fix it.',
                    style: KsType.body.copyWith(color: c.textSecondary),
                  ),
                  const SizedBox(height: KsSpace.xl),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(KsSpace.lg),
                    decoration: BoxDecoration(
                      color: c.inset,
                      borderRadius: BorderRadius.circular(KsRadius.card),
                      border: Border.all(color: c.borderSubtle),
                    ),
                    child: SelectableText(
                      '$error\n\n${stack ?? ''}',
                      maxLines: 14,
                      style: KsType.small.copyWith(color: c.textPrimary),
                    ),
                  ),
                  const SizedBox(height: KsSpace.lg),
                  SelectableText(
                    'Log: %APPDATA%\\KeySense\\KeySense\\keysense.log',
                    style: KsType.caption.copyWith(color: c.textTertiary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
