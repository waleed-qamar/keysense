import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../app/widgets.dart';
import '../../domain/tracking.dart';

final _idleMinutesProvider = StateProvider<double>((_) => 2);
final _autostartProvider = StateProvider<bool>((_) => false);

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final settings = ref.read(settingsProvider);
    final idle = await settings.idleTimeout();
    final auto = await ref.read(startupServiceProvider).isEnabled();
    if (!mounted) return;
    ref.read(_idleMinutesProvider.notifier).state = idle.inSeconds / 60;
    ref.read(_autostartProvider.notifier).state = auto;
  }

  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    final live = ref.watch(liveSnapshotProvider).valueOrNull;
    final mode = live?.mode ?? TrackingMode.standard;
    final idleMinutes = ref.watch(_idleMinutesProvider);
    final autostart = ref.watch(_autostartProvider);
    final theme = ref.watch(themeModeProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Settings', style: KsType.title.copyWith(color: c.textPrimary)),
        const SizedBox(height: KsSpace.xl),

        _section(c, 'Tracking', [
          for (final m in TrackingMode.values)
            _radio(
              c,
              selected: mode == m,
              label: switch (m) {
                TrackingMode.standard => 'Standard',
                TrackingMode.private => 'Private mode',
                TrackingMode.paused => 'Paused',
              },
              hint: switch (m) {
                TrackingMode.standard =>
                  'Key counts, sessions, and which application was in front.',
                TrackingMode.private =>
                  'Key counts and sessions only. No application is written to '
                      'disk.',
                TrackingMode.paused => 'Collect nothing until resumed.',
              },
              onTap: () => ref.read(collectorProvider).setMode(m),
            ),
          const SizedBox(height: KsSpace.lg),
          _sliderRow(
            c,
            label: 'End a session after',
            value: '${idleMinutes.round()} min of inactivity',
            slider: Slider(
              value: idleMinutes.clamp(0.5, 30),
              min: 0.5,
              max: 30,
              divisions: 59,
              activeColor: c.accent,
              onChanged: (v) =>
                  ref.read(_idleMinutesProvider.notifier).state = v,
              onChangeEnd: (v) => ref
                  .read(collectorProvider)
                  .setIdleTimeout(Duration(seconds: (v * 60).round())),
            ),
          ),
        ]),

        _section(c, 'Startup', [
          _toggleRow(
            c,
            label: 'Launch KeySense when I sign in',
            hint: 'Uses the standard per-user startup entry. No administrator '
                'privilege is required.',
            value: autostart,
            onChanged: (v) async {
              ref.read(_autostartProvider.notifier).state = v;
              await ref.read(startupServiceProvider).setEnabled(v);
              await ref.read(settingsProvider).setAutostart(v);
            },
          ),
        ]),

        _section(c, 'Appearance', [
          Row(
            children: [
              Expanded(
                child: Text('Theme',
                    style: KsType.body.copyWith(color: c.textPrimary)),
              ),
              KsSegmented<String>(
                options: const ['system', 'dark', 'light'],
                selected: theme,
                labelOf: (t) => t[0].toUpperCase() + t.substring(1),
                onChanged: (t) {
                  ref.read(themeModeProvider.notifier).state = t;
                  ref.read(settingsProvider).setThemeMode(t);
                },
              ),
            ],
          ),
        ]),

        _section(c, 'Excluded applications', [
          Text(
            'While an excluded application is in front, KeySense records '
            'nothing at all — not per-application statistics, and not the '
            'global totals either.',
            style: KsType.body.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: KsSpace.md),
          Container(
            padding: const EdgeInsets.all(KsSpace.lg),
            decoration: BoxDecoration(
              color: c.inset,
              borderRadius: BorderRadius.circular(KsRadius.control),
              border: Border.all(color: c.borderSubtle),
            ),
            child: Text(
              'Excluding an application reduces exposure but is not complete '
              'protection: passwords are also typed into browsers, sign-in '
              'prompts, installers, and UAC dialogs.',
              style: KsType.caption.copyWith(color: c.textSecondary, height: 1.5),
            ),
          ),
          const SizedBox(height: KsSpace.md),
          _ExclusionEditor(),
        ]),
      ],
    );
  }

  Widget _section(KsColors c, String title, List<Widget> children) => Padding(
        padding: const EdgeInsets.only(bottom: KsSpace.gutter),
        child: KsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KsSectionHeader(title),
              ...children,
            ],
          ),
        ),
      );

  Widget _radio(
    KsColors c, {
    required bool selected,
    required String label,
    required String hint,
    required VoidCallback onTap,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: KsSpace.sm),
        child: KsClickable(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(KsSpace.lg),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(KsRadius.control),
              border: Border.all(
                  color: selected ? c.accent : c.borderSubtle),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.only(top: 3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: selected ? c.accent : c.borderStrong),
                  ),
                  child: selected
                      ? Center(
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle, color: c.accent),
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: KsSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style: KsType.body.copyWith(color: c.textPrimary)),
                      const SizedBox(height: 2),
                      Text(hint,
                          style: KsType.caption
                              .copyWith(color: c.textTertiary, height: 1.4)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _toggleRow(
    KsColors c, {
    required String label,
    required String hint,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) =>
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: KsType.body.copyWith(color: c.textPrimary)),
                const SizedBox(height: 2),
                Text(hint,
                    style: KsType.caption
                        .copyWith(color: c.textTertiary, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(width: KsSpace.xl),
          Switch(
            value: value,
            activeThumbColor: c.onAccent,
            activeTrackColor: c.accent,
            onChanged: onChanged,
          ),
        ],
      );

  Widget _sliderRow(
    KsColors c, {
    required String label,
    required String value,
    required Widget slider,
  }) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child:
                    Text(label, style: KsType.body.copyWith(color: c.textPrimary)),
              ),
              Text(value,
                  style: KsType.small.copyWith(color: c.textSecondary)),
            ],
          ),
          slider,
        ],
      );
}

class _ExclusionEditor extends ConsumerStatefulWidget {
  @override
  ConsumerState<_ExclusionEditor> createState() => _ExclusionEditorState();
}

class _ExclusionEditorState extends ConsumerState<_ExclusionEditor> {
  Set<String> _paths = {};
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final p = await ref.read(settingsProvider).excludedPaths();
      if (mounted) setState(() => _paths = p);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save(Set<String> next) async {
    setState(() => _paths = next);
    await ref.read(collectorProvider).setExcludedPaths(next);
  }

  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final p in _paths)
          Padding(
            padding: const EdgeInsets.only(bottom: KsSpace.sm),
            child: Row(
              children: [
                Expanded(
                  child: Text(p,
                      style: KsType.small.copyWith(color: c.textPrimary)),
                ),
                KsClickable(
                  onTap: () => _save({..._paths}..remove(p)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: KsSpace.sm, vertical: 4),
                    child: Text('Remove',
                        style: KsType.small.copyWith(color: c.danger)),
                  ),
                ),
              ],
            ),
          ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                style: KsType.small.copyWith(color: c.textPrimary),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: r'Full path, e.g. C:\Program Files\1Password\1Password.exe',
                  hintStyle: KsType.small.copyWith(color: c.textTertiary),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(KsRadius.control),
                    borderSide: BorderSide(color: c.borderStrong),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(KsRadius.control),
                    borderSide: BorderSide(color: c.accent),
                  ),
                ),
                onSubmitted: (v) {
                  if (v.trim().isEmpty) return;
                  _save({..._paths, v.trim()});
                  _controller.clear();
                },
              ),
            ),
            const SizedBox(width: KsSpace.md),
            KsButton(
              label: 'Add',
              primary: false,
              onTap: () {
                final v = _controller.text.trim();
                if (v.isEmpty) return;
                _save({..._paths, v});
                _controller.clear();
              },
            ),
          ],
        ),
      ],
    );
  }
}
