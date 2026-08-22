import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:keysense_win32/keysense_win32.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../app/widgets.dart';
import '../../domain/tracking.dart';

enum _Health { healthy, degraded, error, off }

class DiagnosticsScreen extends ConsumerWidget {
  const DiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = KsTheme.of(context);
    final stats = ref.watch(nativeStatsProvider).valueOrNull ?? NativeStats.empty;
    final live = ref.watch(liveSnapshotProvider).valueOrNull;
    final collector = ref.watch(collectorProvider);
    final paths = ref.watch(appPathsProvider);

    final hookHealth = switch (live?.health) {
      TrackingHealth.error => _Health.error,
      TrackingHealth.paused => _Health.off,
      _ => stats.isHealthy ? _Health.healthy : _Health.error,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Diagnostics',
                      style: KsType.title.copyWith(color: c.textPrimary)),
                  const SizedBox(height: KsSpace.xs),
                  Text('Local only. Nothing here is transmitted anywhere.',
                      style: KsType.caption.copyWith(color: c.textTertiary)),
                ],
              ),
            ),
            KsButton(
              label: 'Copy diagnostics',
              primary: false,
              onTap: () => Clipboard.setData(ClipboardData(
                  text: _report(stats, live, collector, paths.databaseFile.path))),
            ),
            if (hookHealth == _Health.error) ...[
              const SizedBox(width: KsSpace.md),
              KsButton(
                label: 'Retry',
                onTap: () => ref.read(collectorProvider).start(),
              ),
            ],
          ],
        ),
        const SizedBox(height: KsSpace.xl),

        KsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const KsSectionHeader('Subsystems'),
              _status(c, 'Keyboard hook', hookHealth,
                  detail: 'generation ${stats.generation} · '
                      '${stats.rearmCount} re-arms'),
              _status(c, 'Foreground tracking',
                  stats.appSlotCount > 0 ? _Health.healthy : _Health.degraded,
                  detail: '${stats.appSlotCount - 1} application'
                      '${stats.appSlotCount == 2 ? '' : 's'} seen'),
              _status(
                  c,
                  'Database',
                  collector.isDatabaseDegraded
                      ? _Health.degraded
                      : _Health.healthy,
                  detail: collector.databaseErrors == 0
                      ? 'no errors'
                      : '${collector.databaseErrors} errors'),
            ],
          ),
        ),
        const SizedBox(height: KsSpace.gutter),

        KsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const KsSectionHeader('Counters'),
              LayoutBuilder(builder: (context, box) {
                final w = (box.maxWidth - KsSpace.gutter * 3) / 4;
                final items = [
                  ('Events received', formatCount(stats.eventsProduced)),
                  ('Events dropped', formatCount(stats.eventsDropped)),
                  ('Queue depth', formatCount(stats.queueDepth)),
                  ('Hook re-arms', formatCount(stats.rearmCount)),
                ];
                return Wrap(
                  spacing: KsSpace.gutter,
                  runSpacing: KsSpace.gutter,
                  children: [
                    for (final i in items)
                      SizedBox(
                        width: w.clamp(140.0, double.infinity),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(i.$1.toUpperCase(),
                                style: KsType.label
                                    .copyWith(color: c.textSecondary)),
                            const SizedBox(height: 6),
                            Text(i.$2,
                                style: KsType.title
                                    .copyWith(color: c.textPrimary)),
                          ],
                        ),
                      ),
                  ],
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: KsSpace.gutter),

        KsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const KsSectionHeader('Known blind spots'),
              Text(
                'KeySense runs without administrator privilege by design, so '
                'Windows does not deliver it input typed into elevated '
                'applications or the secure desktop. Those keystrokes are '
                'absent from every number in this app — they are not counted '
                'and not stored anywhere.',
                style:
                    KsType.body.copyWith(color: c.textSecondary, height: 1.5),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _status(KsColors c, String label, _Health health,
      {required String detail}) {
    final (text, color, glyph) = switch (health) {
      _Health.healthy => ('Healthy', c.success, '●'),
      _Health.degraded => ('Degraded', c.warning, '❙'),
      _Health.error => ('Error', c.danger, '▲'),
      _Health.off => ('Paused', c.textTertiary, '❙❙'),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: KsSpace.md),
      child: Row(
        children: [
          SizedBox(
            width: 200,
            child:
                Text(label, style: KsType.body.copyWith(color: c.textPrimary)),
          ),
          SizedBox(
            width: 120,
            child: Row(
              children: [
                Text(glyph, style: TextStyle(fontSize: 10, color: color)),
                const SizedBox(width: KsSpace.sm),
                Text(text, style: KsType.small.copyWith(color: color)),
              ],
            ),
          ),
          Expanded(
            child: Text(detail,
                style: KsType.small.copyWith(color: c.textTertiary)),
          ),
        ],
      ),
    );
  }

  /// Plain text safe to paste in public: no key data, no application paths.
  String _report(NativeStats s, dynamic live, dynamic collector, String dbPath) {
    return [
      'KeySense diagnostics',
      'generated: ${DateTime.now().toUtc().toIso8601String()}',
      '',
      'hook state:      ${s.hookState}',
      'generation:      ${s.generation}',
      'rearms:          ${s.rearmCount}',
      'events received: ${s.eventsProduced}',
      'events dropped:  ${s.eventsDropped}',
      'queue depth:     ${s.queueDepth}',
      'app slots:       ${s.appSlotCount}',
      'db degraded:     ${collector.isDatabaseDegraded}',
      'db errors:       ${collector.databaseErrors}',
      'tracking health: ${live?.health}',
      'tracking mode:   ${live?.mode}',
    ].join('\n');
  }
}
