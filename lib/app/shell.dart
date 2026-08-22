import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/tracking.dart';
import '../features/applications/applications_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/diagnostics/diagnostics_screen.dart';
import '../features/keyboard/keyboard_screen.dart';
import '../features/live/live_screen.dart';
import '../features/privacy/privacy_screen.dart';
import '../features/sessions/sessions_screen.dart';
import '../features/settings/settings_screen.dart';
import 'providers.dart';
import 'theme.dart';
import 'tokens.dart';
import 'widgets.dart';

enum KsScreen {
  dashboard('Dashboard'),
  live('Live'),
  keyboard('Keyboard'),
  sessions('Sessions'),
  applications('Applications'),
  settings('Settings'),
  privacy('Privacy'),
  diagnostics('Diagnostics');

  const KsScreen(this.label);
  final String label;

  static const main = [dashboard, live, keyboard, sessions, applications];
  static const system = [settings, privacy, diagnostics];
}

final screenProvider = StateProvider<KsScreen>((_) => KsScreen.dashboard);

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = KsTheme.of(context);
    final screen = ref.watch(screenProvider);
    final live = ref.watch(liveSnapshotProvider).valueOrNull;
    final isPaused = live?.mode == TrackingMode.paused;

    return Scaffold(
      backgroundColor: c.canvas,
      body: Column(
        children: [
          const _TitleBar(),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _NavRail(),
                Expanded(
                  child: Container(
                    color: c.canvas,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(KsSpace.xl),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1440),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (isPaused) const _PausedBanner(),
                              _body(screen),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(KsScreen screen) => switch (screen) {
        KsScreen.dashboard => const DashboardScreen(),
        KsScreen.live => const LiveScreen(),
        KsScreen.keyboard => const KeyboardScreen(),
        KsScreen.sessions => const SessionsScreen(),
        KsScreen.applications => const ApplicationsScreen(),
        KsScreen.settings => const SettingsScreen(),
        KsScreen.privacy => const PrivacyScreen(),
        KsScreen.diagnostics => const DiagnosticsScreen(),
      };
}

class _TitleBar extends ConsumerWidget {
  const _TitleBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = KsTheme.of(context);
    return Container(
      height: 56,
      padding: const EdgeInsets.only(left: 20, right: 8),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(bottom: BorderSide(color: c.borderSubtle)),
      ),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: c.raised,
              borderRadius: BorderRadius.circular(KsRadius.control),
              border: Border.all(color: c.borderStrong),
            ),
            alignment: Alignment.center,
            child: Text('K',
                style: KsType.caption.copyWith(
                    color: c.accent, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: KsSpace.sm),
          Text('KeySense',
              style: KsType.bodyStrong.copyWith(color: c.textPrimary)),
          const Spacer(),
          const TrackingPill(),
          const SizedBox(width: KsSpace.sm),
          const _ThemeToggle(),
        ],
      ),
    );
  }
}

class _ThemeToggle extends ConsumerWidget {
  const _ThemeToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = KsTheme.of(context);
    final mode = ref.watch(themeModeProvider);
    return Tooltip(
      message: 'Appearance',
      child: KsClickable(
        onTap: () {
          final next = mode == 'dark' ? 'light' : 'dark';
          ref.read(themeModeProvider.notifier).state = next;
          ref.read(settingsProvider).setThemeMode(next);
        },
        child: SizedBox(
          width: 32,
          height: 28,
          child: Icon(
            mode == 'dark' ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
            size: 16,
            color: c.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// The most important component in the product: at every moment, on every
/// screen, the user can tell whether KeySense is recording.
///
/// Each state carries a glyph as well as a colour — information is never
/// conveyed by colour alone.
class TrackingPill extends ConsumerWidget {
  const TrackingPill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = KsTheme.of(context);
    final live = ref.watch(liveSnapshotProvider).valueOrNull;

    final (glyph, label, color, filled) = switch (live?.health) {
      TrackingHealth.error => ('▲', 'Error', c.danger, true),
      TrackingHealth.paused => ('❙❙', 'Paused', c.warning, true),
      TrackingHealth.active when live?.mode == TrackingMode.private =>
        ('◌', 'Private mode', c.accent, false),
      TrackingHealth.active => ('●', 'Tracking', c.success, true),
      _ => ('◌', 'Starting', c.textSecondary, false),
    };

    return PopupMenuButton<TrackingMode>(
      tooltip: 'Tracking',
      position: PopupMenuPosition.under,
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(KsRadius.card),
        side: BorderSide(color: c.borderStrong),
      ),
      onSelected: (m) => ref.read(collectorProvider).setMode(m),
      itemBuilder: (_) => [
        _modeItem(c, TrackingMode.standard, '●', 'Standard',
            'Key counts, sessions, and application names.'),
        _modeItem(c, TrackingMode.private, '◌', 'Private mode',
            'Key counts and sessions only. No application is recorded.'),
        _modeItem(c, TrackingMode.paused, '❙❙', 'Pause tracking',
            'Collect nothing until resumed.'),
      ],
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: filled ? color.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(KsRadius.control),
          border: Border.all(color: color),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(glyph, style: TextStyle(fontSize: 11, color: color)),
            const SizedBox(width: KsSpace.sm),
            Text(label,
                style: KsType.small.copyWith(
                    color: color, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<TrackingMode> _modeItem(KsColors c, TrackingMode mode,
          String glyph, String label, String hint) =>
      PopupMenuItem(
        value: mode,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 18,
              child: Text(glyph,
                  style: TextStyle(fontSize: 11, color: c.textSecondary)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label, style: KsType.small.copyWith(color: c.textPrimary)),
                  const SizedBox(height: 2),
                  Text(hint,
                      style: KsType.caption.copyWith(color: c.textTertiary)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _NavRail extends ConsumerWidget {
  const _NavRail();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = KsTheme.of(context);
    final current = ref.watch(screenProvider);
    final lifetime = ref.watch(lifetimeTotalProvider).valueOrNull ?? 0;
    final days = ref.watch(daysTrackedProvider).valueOrNull ?? 0;

    return Container(
      width: 240,
      padding: const EdgeInsets.symmetric(
          horizontal: KsSpace.md, vertical: KsSpace.lg),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(right: BorderSide(color: c.borderSubtle)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final s in KsScreen.main) _navItem(c, ref, s, current),
          const SizedBox(height: KsSpace.xl),
          Padding(
            padding: const EdgeInsets.fromLTRB(KsSpace.lg, 0, 0, KsSpace.sm),
            child: Text('SYSTEM',
                style: KsType.label.copyWith(color: c.textTertiary)),
          ),
          for (final s in KsScreen.system) _navItem(c, ref, s, current),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(KsSpace.md),
            child: Text(
              '${formatCount(lifetime)} keys · $days day${days == 1 ? '' : 's'}',
              style: KsType.caption.copyWith(color: c.textTertiary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem(
      KsColors c, WidgetRef ref, KsScreen screen, KsScreen current) {
    final selected = screen == current;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: KsClickable(
        onTap: () => ref.read(screenProvider.notifier).state = screen,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: KsSpace.md),
          decoration: BoxDecoration(
            color: selected ? c.accentMuted : Colors.transparent,
            borderRadius: BorderRadius.circular(KsRadius.control),
          ),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: selected ? c.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: KsSpace.sm),
              Text(
                screen.label,
                style: KsType.body.copyWith(
                  color: selected ? c.textPrimary : c.textSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PausedBanner extends ConsumerWidget {
  const _PausedBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = KsTheme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: KsSpace.xl),
      padding: const EdgeInsets.symmetric(
          horizontal: KsSpace.lg, vertical: KsSpace.md),
      decoration: BoxDecoration(
        color: c.raised,
        borderRadius: BorderRadius.circular(KsRadius.card),
        border: Border.all(color: c.borderStrong),
      ),
      child: Row(
        children: [
          Text('❙❙', style: TextStyle(fontSize: 12, color: c.warning)),
          const SizedBox(width: KsSpace.sm),
          Expanded(
            child: Text(
              'Tracking is paused. Resume to continue collecting statistics.',
              style: KsType.small.copyWith(color: c.textPrimary),
            ),
          ),
          KsButton(
            label: 'Resume',
            onTap: () =>
                ref.read(collectorProvider).setMode(TrackingMode.standard),
          ),
        ],
      ),
    );
  }
}
