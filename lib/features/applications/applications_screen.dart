import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../app/widgets.dart';
import '../../data/statistics_reader.dart';
import '../dashboard/dashboard_screen.dart' show MetricDefs;

class ApplicationsScreen extends ConsumerWidget {
  const ApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = KsTheme.of(context);
    final range = ref.watch(rangeProvider);
    final all = ref.watch(applicationsProvider).valueOrNull ?? const [];
    final active = all.where((a) => !a.isExcluded).toList();
    final excluded = all.where((a) => a.isExcluded).toList();
    final total = active.fold<int>(0, (a, b) => a + b.totalPresses);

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
                  Text('Applications',
                      style: KsType.title.copyWith(color: c.textPrimary)),
                  const SizedBox(height: KsSpace.xs),
                  Text(
                    'Attribution is by executable. KeySense does not read '
                    'window titles or document names.',
                    style: KsType.caption.copyWith(color: c.textTertiary),
                  ),
                ],
              ),
            ),
            KsSegmented<StatsRange>(
              options: StatsRange.values,
              selected: range,
              labelOf: (r) => r.label,
              onChanged: (r) => ref.read(rangeProvider.notifier).state = r,
            ),
          ],
        ),
        const SizedBox(height: KsSpace.xl),
        KsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const KsTableHeader(children: [
                KsHeaderCell('Application'),
                KsHeaderCell('Share', width: 140),
                KsHeaderCell('Keys', width: 90, align: TextAlign.right),
                KsHeaderCell('Active', width: 90, align: TextAlign.right),
                KsHeaderCell('Est. words', width: 90, align: TextAlign.right),
                KsHeaderCell('Est. WPM', width: 80, align: TextAlign.right),
                KsHeaderCell('Corrections', width: 100, align: TextAlign.right),
              ]),
              if (active.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: KsSpace.huge),
                  child: Center(
                    child: Text('No application activity yet.',
                        style: KsType.body.copyWith(color: c.textSecondary)),
                  ),
                )
              else
                for (final a in active) _row(c, a, total),
            ],
          ),
        ),
        if (excluded.isNotEmpty) ...[
          const SizedBox(height: KsSpace.gutter),
          KsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KsSectionHeader(
                  'Excluded applications',
                  trailing: Text(
                    'Nothing is recorded while these are in front',
                    style: KsType.caption.copyWith(color: c.textTertiary),
                  ),
                ),
                for (final a in excluded)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: KsSpace.sm),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(a.displayName,
                              style:
                                  KsType.small.copyWith(color: c.textPrimary)),
                        ),
                        Text(a.executablePath,
                            style:
                                KsType.caption.copyWith(color: c.textTertiary)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _row(KsColors c, ApplicationSummary a, int total) {
    final wpm = a.estimatedWpm;
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: KsSpace.md),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.borderSubtle)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: c.raised,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: c.borderSubtle),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    a.displayName.isEmpty
                        ? '?'
                        : a.displayName[0].toUpperCase(),
                    style: KsType.caption.copyWith(
                        color: c.textSecondary, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: KsSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(a.displayName,
                          overflow: TextOverflow.ellipsis,
                          style: KsType.small.copyWith(color: c.textPrimary)),
                      Text(a.executablePath,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              KsType.caption.copyWith(color: c.textTertiary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 140,
            child: Tooltip(
              message: MetricDefs.share,
              child: Row(
                children: [
                  Expanded(
                    child: KsBar(
                        fraction: total == 0 ? 0 : a.totalPresses / total,
                        height: 4),
                  ),
                  const SizedBox(width: KsSpace.sm),
                  SizedBox(
                    width: 36,
                    child: Text(
                      total == 0
                          ? '—'
                          : '${((a.totalPresses / total) * 100).round()}%',
                      textAlign: TextAlign.right,
                      style: KsType.caption.copyWith(color: c.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 90,
            child: Text(formatCount(a.totalPresses),
                textAlign: TextAlign.right,
                style: KsType.small.copyWith(color: c.textPrimary)),
          ),
          SizedBox(
            width: 90,
            child: Text(formatDuration(a.activeTypingMs),
                textAlign: TextAlign.right,
                style: KsType.small.copyWith(color: c.textSecondary)),
          ),
          SizedBox(
            width: 90,
            child: Text(formatCount(a.estimatedWords),
                textAlign: TextAlign.right,
                style: KsType.small.copyWith(color: c.textSecondary)),
          ),
          SizedBox(
            width: 80,
            child: Text(wpm == null ? '—' : wpm.round().toString(),
                textAlign: TextAlign.right,
                style: KsType.small.copyWith(color: c.textPrimary)),
          ),
          SizedBox(
            width: 100,
            child: Text(formatPercent(a.correctionRatio),
                textAlign: TextAlign.right,
                style: KsType.small.copyWith(color: c.textSecondary)),
          ),
        ],
      ),
    );
  }
}
