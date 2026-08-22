import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../app/widgets.dart';
import '../dashboard/dashboard_screen.dart' show MetricDefs;

/// Near-real-time session view. Reads only the live snapshot pushed by the
/// collector — it never queries the database, which is why it stays smooth and
/// why activity is visible before it has been flushed.
class LiveScreen extends ConsumerWidget {
  const LiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = KsTheme.of(context);
    final live = ref.watch(liveSnapshotProvider).valueOrNull;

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
                  Text('Live session',
                      style: KsType.title.copyWith(color: c.textPrimary)),
                  const SizedBox(height: KsSpace.xs),
                  Text('Updates once per second',
                      style: KsType.caption.copyWith(color: c.textTertiary)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: KsSpace.xl),
        if (live == null || !live.hasSession)
          KsCard(
            padding: const EdgeInsets.symmetric(
                vertical: 64, horizontal: KsSpace.cardPadding),
            child: const KsEmptyState(
              message:
                  'No active session. Start typing and KeySense will begin one.',
            ),
          )
        else ...[
          _header(c, live),
          const SizedBox(height: KsSpace.gutter),
          _tiles(live),
          const SizedBox(height: KsSpace.gutter),
          _strip(c, live),
        ],
      ],
    );
  }

  Widget _header(KsColors c, dynamic live) => KsCard(
        padding: const EdgeInsets.all(KsSpace.xl),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SESSION TIME',
                      style: KsType.label.copyWith(color: c.textSecondary)),
                  const SizedBox(height: 6),
                  Text(
                    formatClock(live.sessionElapsedMs as int),
                    style: KsType.display.copyWith(
                      color: c.textPrimary,
                      fontSize: 64,
                      height: 1,
                      letterSpacing: -1.9,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('CURRENT APPLICATION',
                      style: KsType.label.copyWith(color: c.textSecondary)),
                  const SizedBox(height: 6),
                  Text(
                    (live.applicationName as String?) ?? 'Unknown',
                    style: KsType.section.copyWith(color: c.textPrimary),
                  ),
                  if (live.applicationPath != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      live.applicationPath as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: KsType.caption.copyWith(color: c.textTertiary),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );

  Widget _tiles(dynamic live) {
    final wpm = live.estimatedWpm as double?;
    return LayoutBuilder(builder: (context, box) {
      final w = (box.maxWidth - KsSpace.gutter * 3) / 4;
      final tiles = [
        ('Keys', formatCount(live.presses as int), MetricDefs.keys),
        ('Est. words', formatCount(live.estimatedWords as double),
            MetricDefs.words),
        ('Est. WPM', wpm == null ? '—' : wpm.round().toString(), MetricDefs.wpm),
        ('Correction ratio', formatPercent(live.correctionRatio as double),
            MetricDefs.corrections),
      ];
      return Wrap(
        spacing: KsSpace.gutter,
        runSpacing: KsSpace.gutter,
        children: [
          for (final t in tiles)
            SizedBox(
              width: w.clamp(160.0, double.infinity),
              child: KsStatTile(label: t.$1, value: t.$2, definition: t.$3),
            ),
        ],
      );
    });
  }

  Widget _strip(KsColors c, dynamic live) {
    final buckets = (live.recentBuckets as List<int>);
    final max = buckets.isEmpty ? 0 : buckets.reduce((a, b) => a > b ? a : b);

    return KsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KsSectionHeader(
            'Last five minutes',
            trailing: Text('Ten-second buckets',
                style: KsType.caption.copyWith(color: c.textTertiary)),
          ),
          Container(
            height: 96,
            padding: const EdgeInsets.all(KsSpace.md),
            decoration: BoxDecoration(
              color: c.inset,
              borderRadius: BorderRadius.circular(KsRadius.control),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < buckets.length; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(
                    child: FractionallySizedBox(
                      heightFactor:
                          max == 0 ? 0.02 : (buckets[i] / max).clamp(0.02, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: buckets[i] == 0 ? c.borderSubtle : c.accent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
