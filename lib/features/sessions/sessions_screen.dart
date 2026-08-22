import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../app/widgets.dart';
import '../../data/statistics_reader.dart';

class SessionsScreen extends ConsumerWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = KsTheme.of(context);
    final range = ref.watch(rangeProvider);
    final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];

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
                  Text('Sessions',
                      style: KsType.title.copyWith(color: c.textPrimary)),
                  const SizedBox(height: KsSpace.xs),
                  Tooltip(
                    message: 'A session starts when you begin typing and ends '
                        'after two minutes of inactivity, or when your PC '
                        'locks or sleeps.',
                    child: Text(
                      '${sessions.length} session'
                      '${sessions.length == 1 ? '' : 's'} · ${range.label}',
                      style: KsType.caption.copyWith(color: c.textTertiary),
                    ),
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
                KsHeaderCell('Date', width: 100),
                KsHeaderCell('Start', width: 70),
                KsHeaderCell('Duration', width: 90, align: TextAlign.right),
                KsHeaderCell('Active', width: 90, align: TextAlign.right),
                KsHeaderCell('Application'),
                KsHeaderCell('Keys', width: 80, align: TextAlign.right),
                KsHeaderCell('Est. words', width: 90, align: TextAlign.right),
                KsHeaderCell('Est. WPM', width: 80, align: TextAlign.right),
                KsHeaderCell('Corrections', width: 100, align: TextAlign.right),
              ]),
              if (sessions.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: KsSpace.huge),
                  child: Center(
                    child: Text('No sessions in this range.',
                        style: KsType.body.copyWith(color: c.textSecondary)),
                  ),
                )
              else
                for (final s in sessions) _row(c, s),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(KsColors c, SessionSummary s) {
    final wpm = s.estimatedWpm;
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: KsSpace.md),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.borderSubtle)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(s.dateKey,
                style: KsType.small.copyWith(color: c.textSecondary)),
          ),
          SizedBox(
            width: 70,
            child: Text(_time(s.startedAt),
                style: KsType.small.copyWith(color: c.textSecondary)),
          ),
          SizedBox(
            width: 90,
            child: Text(formatDuration(s.wallClockMs),
                textAlign: TextAlign.right,
                style: KsType.small.copyWith(color: c.textPrimary)),
          ),
          SizedBox(
            width: 90,
            child: Tooltip(
              message: 'Time spent actually typing. Gaps longer than five '
                  'seconds are not counted, so this is always less than '
                  'session length.',
              child: Text(formatDuration(s.activeTypingMs),
                  textAlign: TextAlign.right,
                  style: KsType.small.copyWith(color: c.textSecondary)),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: KsSpace.lg),
              child: Text(s.applicationLabel,
                  overflow: TextOverflow.ellipsis,
                  style: KsType.small.copyWith(color: c.textPrimary)),
            ),
          ),
          SizedBox(
            width: 80,
            child: Text(formatCount(s.totalPresses),
                textAlign: TextAlign.right,
                style: KsType.small.copyWith(color: c.textPrimary)),
          ),
          SizedBox(
            width: 90,
            child: Text(formatCount(s.estimatedWords),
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
            child: Text(formatCount(s.correctionPresses),
                textAlign: TextAlign.right,
                style: KsType.small.copyWith(color: c.textSecondary)),
          ),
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
