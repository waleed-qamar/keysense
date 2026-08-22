import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../app/widgets.dart';
import '../../data/statistics_reader.dart';
import '../../domain/keyboard_layout.dart';
import '../keyboard/heatmap.dart';
import '../share/share_card.dart';

/// Metric definitions, verbatim from the design spec. These are the product's
/// promise that every number is explainable (PRD principle P4).
class MetricDefs {
  static const keys =
      'Total key presses. Holding a key counts once, not once per repeat.';
  static const words = 'Character keys and spaces divided by five — the '
      'standard word-length convention. An estimate, not a word count.';
  static const active = 'Time spent actually typing. Gaps longer than five '
      'seconds are not counted, so this is always less than session length.';
  static const wpm = 'Estimated words divided by active typing time. Measured '
      'from everyday typing, so it is not comparable to a typing test. Hidden '
      'below 30 seconds of activity.';
  static const corrections = 'Backspace and Delete presses as a share of '
      'character keys. It shows how much you revise — it does not measure '
      'errors or accuracy.';
  static const sessions = 'A session starts when you begin typing and ends '
      'after two minutes of inactivity, or when your PC locks or sleeps.';
  static const share = 'Share of key presses made while this application was '
      'in the foreground.';

  const MetricDefs._();
}

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = KsTheme.of(context);
    final range = ref.watch(rangeProvider);
    final summary =
        ref.watch(dashboardSummaryProvider).valueOrNull ?? DashboardSummary.empty;
    final keyCounts = ref.watch(keyCountsProvider).valueOrNull ?? const [];

    if (summary.totalPresses == 0 && keyCounts.isEmpty) {
      return const SizedBox(
        height: 420,
        child: KsEmptyState(
          message: 'No keyboard activity yet. Start typing and KeySense will '
              'build your keyboard profile.',
        ),
      );
    }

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
                  Text(range.label,
                      style: KsType.title.copyWith(color: c.textPrimary)),
                  const SizedBox(height: KsSpace.xs),
                  Text(_subtitle(),
                      style: KsType.caption.copyWith(color: c.textTertiary)),
                ],
              ),
            ),
            KsButton(
              label: 'Share card',
              primary: false,
              onTap: () => showShareCardDialog(context, ref),
            ),
            const SizedBox(width: KsSpace.md),
            KsSegmented<StatsRange>(
              options: StatsRange.values,
              selected: range,
              labelOf: (r) => r.label,
              onChanged: (r) => ref.read(rangeProvider.notifier).state = r,
            ),
          ],
        ),
        const SizedBox(height: KsSpace.xl),
        _tiles(summary),
        const SizedBox(height: KsSpace.gutter),
        _chartAndTopKeys(ref, keyCounts),
        const SizedBox(height: KsSpace.gutter),
        _heatmapAndApps(context, ref, keyCounts),
        const SizedBox(height: KsSpace.gutter),
        _recentSessions(context, ref),
      ],
    );
  }

  String _subtitle() {
    final now = DateTime.now();
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    const days = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday',
      'Friday', 'Saturday', 'Sunday'
    ];
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return '${days[now.weekday - 1]} ${now.day} ${months[now.month - 1]}'
        ' · updated $hh:$mm';
  }

  Widget _tiles(DashboardSummary s) {
    final wpm = s.estimatedWpm;
    final delta = s.pressesDelta;
    final deltaLabel = delta == null
        ? null
        : '${delta >= 0 ? '+' : ''}${(delta * 100).toStringAsFixed(0)}% '
            'vs previous';

    return LayoutBuilder(builder: (context, box) {
      const count = 6;
      final width =
          (box.maxWidth - KsSpace.gutter * (count - 1)) / count;
      return Wrap(
        spacing: KsSpace.gutter,
        runSpacing: KsSpace.gutter,
        children: [
          for (final t in [
            ('Keys', formatCount(s.totalPresses), MetricDefs.keys, deltaLabel),
            ('Est. words', formatCount(s.estimatedWords), MetricDefs.words, null),
            ('Active typing', formatDuration(s.activeTypingMs),
                MetricDefs.active, null),
            ('Est. WPM', wpm == null ? '—' : wpm.round().toString(),
                MetricDefs.wpm, null),
            ('Sessions', s.sessionsCount.toString(), MetricDefs.sessions, null),
            ('Correction ratio', formatPercent(s.correctionRatio),
                MetricDefs.corrections, null),
          ])
            SizedBox(
              width: width.clamp(150.0, double.infinity),
              child: KsStatTile(
                label: t.$1,
                value: t.$2,
                definition: t.$3,
                delta: t.$4,
              ),
            ),
        ],
      );
    });
  }

  Widget _chartAndTopKeys(WidgetRef ref, List<KeyCount> keys) {
    final hourly = ref.watch(hourlyActivityProvider).valueOrNull ??
        List<int>.filled(24, 0);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 8, child: _ActivityChart(hourly: hourly)),
          const SizedBox(width: KsSpace.gutter),
          Expanded(flex: 4, child: _TopKeys(keys: keys)),
        ],
      ),
    );
  }

  Widget _heatmapAndApps(
      BuildContext context, WidgetRef ref, List<KeyCount> keys) {
    final counts = {for (final k in keys) k.keyId: k.count};
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 7,
            child: KsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KsSectionHeader(
                    'Keyboard heatmap',
                    trailing: KsClickable(
                      onTap: () {},
                      child: Text('Open full keyboard',
                          style: KsType.small
                              .copyWith(color: KsTheme.of(context).accent)),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(KsSpace.lg),
                    decoration: BoxDecoration(
                      color: KsTheme.of(context).inset,
                      borderRadius: BorderRadius.circular(KsRadius.control),
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topLeft,
                      child: KeyboardHeatmap(
                        counts: counts,
                        unit: 34,
                        gap: 5,
                        interactive: false,
                      ),
                    ),
                  ),
                  const SizedBox(height: KsSpace.lg),
                  const HeatmapLegend(compact: true),
                ],
              ),
            ),
          ),
          const SizedBox(width: KsSpace.gutter),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopApplications(),
                const SizedBox(height: KsSpace.gutter),
                _TopShortcuts(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _recentSessions(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(recentSessionsProvider).valueOrNull ?? const [];
    final c = KsTheme.of(context);

    return KsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const KsSectionHeader('Recent sessions'),
          if (sessions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: KsSpace.xl),
              child: Center(
                child: Text('No sessions in this range.',
                    style: KsType.body.copyWith(color: c.textSecondary)),
              ),
            )
          else ...[
            const KsTableHeader(children: [
              KsHeaderCell('Start', width: 80),
              KsHeaderCell('Application'),
              KsHeaderCell('Duration', width: 90, align: TextAlign.right),
              KsHeaderCell('Keys', width: 90, align: TextAlign.right),
              KsHeaderCell('Est. WPM', width: 90, align: TextAlign.right),
            ]),
            for (final s in sessions)
              Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: KsSpace.md),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.borderSubtle)),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 80,
                      child: Text(_time(s.startedAt),
                          style:
                              KsType.small.copyWith(color: c.textSecondary)),
                    ),
                    Expanded(
                      child: Text(s.applicationLabel,
                          overflow: TextOverflow.ellipsis,
                          style: KsType.small.copyWith(color: c.textPrimary)),
                    ),
                    SizedBox(
                      width: 90,
                      child: Text(formatDuration(s.wallClockMs),
                          textAlign: TextAlign.right,
                          style:
                              KsType.small.copyWith(color: c.textSecondary)),
                    ),
                    SizedBox(
                      width: 90,
                      child: Text(formatCount(s.totalPresses),
                          textAlign: TextAlign.right,
                          style: KsType.small.copyWith(color: c.textPrimary)),
                    ),
                    SizedBox(
                      width: 90,
                      child: Text(
                          s.estimatedWpm == null
                              ? '—'
                              : s.estimatedWpm!.round().toString(),
                          textAlign: TextAlign.right,
                          style: KsType.small.copyWith(color: c.textPrimary)),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  static String _time(int utcMs) {
    final d = DateTime.fromMillisecondsSinceEpoch(utcMs).toLocal();
    return '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }
}

class _ActivityChart extends StatelessWidget {
  const _ActivityChart({required this.hourly});
  final List<int> hourly;

  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    final peak = hourly.fold(0, (a, b) => a > b ? a : b);
    final peakHour = peak == 0 ? null : hourly.indexOf(peak);

    return KsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KsSectionHeader(
            'Typing activity',
            trailing: Text(
              peakHour == null
                  ? 'Keys per hour'
                  : 'Keys per hour · peak ${formatCount(peak)} at '
                      '${peakHour.toString().padLeft(2, '0')}:00',
              style: KsType.caption.copyWith(color: c.textTertiary),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
            decoration: BoxDecoration(
              color: c.inset,
              borderRadius: BorderRadius.circular(KsRadius.control),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 180,
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _AreaChartPainter(
                      values: hourly,
                      line: c.accent,
                      fill: c.accentMuted,
                    ),
                  ),
                ),
                const SizedBox(height: KsSpace.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final h in [0, 4, 8, 12, 16, 20, 23])
                      Text('${h.toString().padLeft(2, '0')}:00',
                          style:
                              KsType.caption.copyWith(color: c.textTertiary)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AreaChartPainter extends CustomPainter {
  _AreaChartPainter({
    required this.values,
    required this.line,
    required this.fill,
  });

  final List<int> values;
  final Color line;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final max = values.fold(0, (a, b) => a > b ? a : b);
    if (max == 0) return;

    const pad = 14.0;
    final dx = size.width / (values.length - 1);
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = i * dx;
      final y = size.height - pad - (values[i] / max) * (size.height - pad * 2);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }

    final area = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(area, Paint()..color = fill.withValues(alpha: 0.55));
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_AreaChartPainter old) =>
      old.values != values || old.line != line;
}

class _TopKeys extends StatelessWidget {
  const _TopKeys({required this.keys});
  final List<KeyCount> keys;

  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    final top = keys.take(8).toList();
    final max = top.isEmpty ? 1 : top.first.count;

    return KsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const KsSectionHeader('Top keys'),
          if (top.isEmpty)
            Text('No keys recorded yet.',
                style: KsType.body.copyWith(color: c.textSecondary))
          else
            for (final k in top)
              Padding(
                padding: const EdgeInsets.only(bottom: KsSpace.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(keyDisplayName(k.keyId),
                              style: KsType.mono
                                  .copyWith(color: c.textPrimary, height: 1.3)),
                        ),
                        Text(formatCount(k.count),
                            style:
                                KsType.small.copyWith(color: c.textSecondary)),
                      ],
                    ),
                    const SizedBox(height: KsSpace.xs + 2),
                    KsBar(fraction: k.count / max),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _TopApplications extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = KsTheme.of(context);
    final apps = (ref.watch(applicationsProvider).valueOrNull ?? const [])
        .where((a) => a.totalPresses > 0)
        .take(5)
        .toList();
    final total = apps.fold<int>(0, (a, b) => a + b.totalPresses);

    return KsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KsSectionHeader(
            'Top applications',
            trailing: Tooltip(
              message: MetricDefs.share,
              child: Text('Application share',
                  style: KsType.caption.copyWith(color: c.textTertiary)),
            ),
          ),
          if (apps.isEmpty)
            Text('No application activity yet.',
                style: KsType.body.copyWith(color: c.textSecondary))
          else
            for (final a in apps)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: KsSpace.sm),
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
                            color: c.textSecondary,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: KsSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.displayName,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  KsType.small.copyWith(color: c.textPrimary)),
                          const SizedBox(height: 2),
                          KsBar(
                              fraction:
                                  total == 0 ? 0 : a.totalPresses / total,
                              height: 4),
                        ],
                      ),
                    ),
                    const SizedBox(width: KsSpace.md),
                    SizedBox(
                      width: 44,
                      child: Text(
                        total == 0
                            ? '—'
                            : '${((a.totalPresses / total) * 100).round()}%',
                        textAlign: TextAlign.right,
                        style: KsType.small.copyWith(color: c.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _TopShortcuts extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = KsTheme.of(context);
    final chords = ref.watch(topChordsProvider).valueOrNull ?? const [];

    return KsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const KsSectionHeader('Top shortcuts'),
          if (chords.isEmpty)
            Text('No shortcuts recorded yet.',
                style: KsType.body.copyWith(color: c.textSecondary))
          else
            for (final ch in chords)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: KsSpace.sm, vertical: 3),
                      decoration: BoxDecoration(
                        color: c.inset,
                        borderRadius: BorderRadius.circular(KsRadius.control),
                        border: Border.all(color: c.borderSubtle),
                      ),
                      child: Text(_prettyChord(ch.chordId),
                          style: KsType.mono.copyWith(color: c.textPrimary)),
                    ),
                    const Spacer(),
                    Text(formatCount(ch.count),
                        style: KsType.small.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  static String _prettyChord(String id) => id
      .split('+')
      .map((part) => part.startsWith('Key') ? part.substring(3) : part)
      .join('+');
}
