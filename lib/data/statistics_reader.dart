import 'package:drift/drift.dart';

import '../core/clock.dart';
import '../domain/metrics.dart';
import 'database.dart';

/// A preset analytics window.
enum StatsRange {
  today('Today'),
  week('7 days'),
  month('30 days'),
  allTime('All time');

  const StatsRange(this.label);
  final String label;
}

class DashboardSummary {
  const DashboardSummary({
    required this.totalPresses,
    required this.characterLikePresses,
    required this.correctionPresses,
    required this.activeTypingMs,
    required this.sessionsCount,
    required this.previousTotalPresses,
  });

  final int totalPresses;
  final int characterLikePresses;
  final int correctionPresses;
  final int activeTypingMs;
  final int sessionsCount;
  final int previousTotalPresses;

  double get estimatedWords => Metrics.estimatedWords(characterLikePresses);
  double? get estimatedWpm => Metrics.estimatedWpm(
      characterLikePresses: characterLikePresses,
      activeTypingMs: activeTypingMs);
  double get correctionRatio => Metrics.correctionRatio(
      correctionPresses: correctionPresses,
      characterLikePresses: characterLikePresses);

  /// Percentage change against the equivalent prior period, or null when
  /// there is no prior data to compare against.
  double? get pressesDelta {
    if (previousTotalPresses == 0) return null;
    return (totalPresses - previousTotalPresses) / previousTotalPresses;
  }

  static const DashboardSummary empty = DashboardSummary(
    totalPresses: 0,
    characterLikePresses: 0,
    correctionPresses: 0,
    activeTypingMs: 0,
    sessionsCount: 0,
    previousTotalPresses: 0,
  );
}

class KeyCount {
  const KeyCount(this.keyId, this.count);
  final String keyId;
  final int count;
}

class ApplicationSummary {
  const ApplicationSummary({
    required this.id,
    required this.displayName,
    required this.executablePath,
    required this.totalPresses,
    required this.characterLikePresses,
    required this.correctionPresses,
    required this.activeTypingMs,
    required this.isExcluded,
  });

  final int id;
  final String displayName;
  final String executablePath;
  final int totalPresses;
  final int characterLikePresses;
  final int correctionPresses;
  final int activeTypingMs;
  final bool isExcluded;

  double? get estimatedWpm => Metrics.estimatedWpm(
      characterLikePresses: characterLikePresses,
      activeTypingMs: activeTypingMs);
  double get correctionRatio => Metrics.correctionRatio(
      correctionPresses: correctionPresses,
      characterLikePresses: characterLikePresses);
  double get estimatedWords => Metrics.estimatedWords(characterLikePresses);
}

class SessionSummary {
  const SessionSummary({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.dateKey,
    required this.wallClockMs,
    required this.activeTypingMs,
    required this.totalPresses,
    required this.characterLikePresses,
    required this.correctionPresses,
    required this.closeReason,
    required this.applicationNames,
  });

  final int id;
  final int startedAt;
  final int? endedAt;
  final String dateKey;
  final int wallClockMs;
  final int activeTypingMs;
  final int totalPresses;
  final int characterLikePresses;
  final int correctionPresses;
  final String? closeReason;
  final List<String> applicationNames;

  double get estimatedWords => Metrics.estimatedWords(characterLikePresses);
  double? get estimatedWpm => Metrics.estimatedWpm(
      characterLikePresses: characterLikePresses,
      activeTypingMs: activeTypingMs);
  double get correctionRatio => Metrics.correctionRatio(
      correctionPresses: correctionPresses,
      characterLikePresses: characterLikePresses);

  String get applicationLabel => switch (applicationNames.length) {
        0 => 'Unknown',
        1 => applicationNames.first,
        _ => '${applicationNames.first} +${applicationNames.length - 1}',
      };
}

/// Read-side queries.
///
/// Every one of these hits a pre-aggregated table with a covering primary key.
/// Nothing here scans `segment_key_counts` for a range query — that table is
/// only ever read for a single session's detail view.
class StatisticsReader {
  StatisticsReader(this.db);

  final KeySenseDatabase db;

  /// Inclusive `[from, to]` local date keys for a range, plus the equivalent
  /// prior window used for delta comparisons.
  ({String from, String to, String prevFrom, String prevTo}) _bounds(
      StatsRange range) {
    final today = DateTime.now();
    String key(DateTime d) => SystemWallClock.formatDateKey(d);

    final days = switch (range) {
      StatsRange.today => 1,
      StatsRange.week => 7,
      StatsRange.month => 30,
      StatsRange.allTime => 0,
    };

    if (days == 0) {
      return (from: '0000-00-00', to: '9999-99-99', prevFrom: '', prevTo: '');
    }

    final from = today.subtract(Duration(days: days - 1));
    return (
      from: key(from),
      to: key(today),
      prevFrom: key(from.subtract(Duration(days: days))),
      prevTo: key(from.subtract(const Duration(days: 1))),
    );
  }

  Future<DashboardSummary> dashboardSummary(StatsRange range) async {
    final b = _bounds(range);

    Future<List<int>> totals(String from, String to) async {
      final row = await db.customSelect(
        'SELECT COALESCE(SUM(total_presses),0) a, '
        'COALESCE(SUM(character_like_presses),0) b, '
        'COALESCE(SUM(correction_presses),0) c, '
        'COALESCE(SUM(active_typing_ms),0) d, '
        'COALESCE(SUM(sessions_count),0) e '
        'FROM daily_stats WHERE date_key BETWEEN ? AND ?',
        variables: [Variable(from), Variable(to)],
      ).getSingle();
      return [
        row.read<int>('a'),
        row.read<int>('b'),
        row.read<int>('c'),
        row.read<int>('d'),
        row.read<int>('e'),
      ];
    }

    final current = await totals(b.from, b.to);
    final previous = b.prevFrom.isEmpty
        ? const [0, 0, 0, 0, 0]
        : await totals(b.prevFrom, b.prevTo);

    return DashboardSummary(
      totalPresses: current[0],
      characterLikePresses: current[1],
      correctionPresses: current[2],
      activeTypingMs: current[3],
      sessionsCount: current[4],
      previousTotalPresses: previous[0],
    );
  }

  /// Per-key counts for a range. Uses the denormalized lifetime table for
  /// all-time so the signature view never scans years of daily rows.
  Future<List<KeyCount>> keyCounts(StatsRange range, {int? limit}) async {
    final b = _bounds(range);
    final sql = range == StatsRange.allTime
        ? 'SELECT key_id, press_count FROM lifetime_key_counts '
            'ORDER BY press_count DESC${limit != null ? ' LIMIT $limit' : ''}'
        : 'SELECT key_id, SUM(press_count) press_count FROM daily_key_counts '
            'WHERE date_key BETWEEN ? AND ? GROUP BY key_id '
            'ORDER BY press_count DESC${limit != null ? ' LIMIT $limit' : ''}';

    final rows = await db
        .customSelect(
          sql,
          variables: range == StatsRange.allTime
              ? const []
              : [Variable(b.from), Variable(b.to)],
        )
        .get();

    return rows
        .map((r) => KeyCount(r.read<String>('key_id'), r.read<int>('press_count')))
        .toList();
  }

  Future<int> lifetimeTotal() async {
    final row = await db
        .customSelect(
            'SELECT COALESCE(SUM(press_count),0) t FROM lifetime_key_counts')
        .getSingle();
    return row.read<int>('t');
  }

  Future<int> daysTracked() async {
    final row = await db
        .customSelect('SELECT COUNT(*) c FROM daily_stats WHERE total_presses > 0')
        .getSingle();
    return row.read<int>('c');
  }

  /// Presses per local hour for the activity chart. Returns 24 buckets.
  Future<List<int>> hourlyActivity(StatsRange range) async {
    final b = _bounds(range);
    final rows = await db.customSelect(
      'SELECT hour, SUM(total_presses) p FROM hourly_stats '
      'WHERE date_key BETWEEN ? AND ? GROUP BY hour',
      variables: [Variable(b.from), Variable(b.to)],
    ).get();

    final out = List.filled(24, 0);
    for (final r in rows) {
      final h = r.read<int>('hour');
      if (h >= 0 && h < 24) out[h] = r.read<int>('p');
    }
    return out;
  }

  Future<List<ApplicationSummary>> applications(StatsRange range) async {
    final b = _bounds(range);
    final rows = await db.customSelect(
      'SELECT a.id, a.display_name, a.executable_path, a.is_excluded, '
      'COALESCE(SUM(s.total_presses),0) tp, '
      'COALESCE(SUM(s.character_like_presses),0) cp, '
      'COALESCE(SUM(s.correction_presses),0) rp, '
      'COALESCE(SUM(s.active_typing_ms),0) am '
      'FROM applications a '
      'LEFT JOIN app_daily_stats s ON s.application_id = a.id '
      'AND s.date_key BETWEEN ? AND ? '
      'GROUP BY a.id ORDER BY tp DESC',
      variables: [Variable(b.from), Variable(b.to)],
    ).get();

    return rows
        .map((r) => ApplicationSummary(
              id: r.read<int>('id'),
              displayName: r.read<String>('display_name'),
              executablePath: r.read<String>('executable_path'),
              totalPresses: r.read<int>('tp'),
              characterLikePresses: r.read<int>('cp'),
              correctionPresses: r.read<int>('rp'),
              activeTypingMs: r.read<int>('am'),
              isExcluded: r.read<int>('is_excluded') == 1,
            ))
        .toList();
  }

  Future<List<({String chordId, int count})>> topChords(
    StatsRange range, {
    int limit = 5,
  }) async {
    final b = _bounds(range);
    final rows = await db.customSelect(
      'SELECT chord_id, SUM(count) c FROM chord_daily_counts '
      'WHERE date_key BETWEEN ? AND ? GROUP BY chord_id '
      'ORDER BY c DESC LIMIT $limit',
      variables: [Variable(b.from), Variable(b.to)],
    ).get();

    return rows
        .map((r) => (chordId: r.read<String>('chord_id'), count: r.read<int>('c')))
        .toList();
  }

  Future<List<SessionSummary>> sessions(StatsRange range, {int? limit}) async {
    final b = _bounds(range);
    final rows = await db.customSelect(
      'SELECT s.*, ('
      '  SELECT GROUP_CONCAT(DISTINCT a.display_name) FROM session_segments g '
      '  LEFT JOIN applications a ON a.id = g.application_id '
      '  WHERE g.session_id = s.id'
      ') apps '
      'FROM sessions s WHERE s.date_key BETWEEN ? AND ? '
      'ORDER BY s.started_at DESC${limit != null ? ' LIMIT $limit' : ''}',
      variables: [Variable(b.from), Variable(b.to)],
    ).get();

    return rows.map((r) {
      final apps = r.read<String?>('apps');
      return SessionSummary(
        id: r.read<int>('id'),
        startedAt: r.read<int>('started_at'),
        endedAt: r.read<int?>('ended_at'),
        dateKey: r.read<String>('date_key'),
        wallClockMs: r.read<int>('wall_clock_ms'),
        activeTypingMs: r.read<int>('active_typing_ms'),
        totalPresses: r.read<int>('total_presses'),
        characterLikePresses: r.read<int>('character_like_presses'),
        correctionPresses: r.read<int>('correction_presses'),
        closeReason: r.read<String?>('close_reason'),
        applicationNames:
            apps == null || apps.isEmpty ? const [] : apps.split(','),
      );
    }).toList();
  }

  Future<int> databaseSizeBytes(String path) async {
    final row = await db
        .customSelect('SELECT page_count * page_size AS s FROM '
            'pragma_page_count(), pragma_page_size()')
        .getSingle();
    return row.read<int>('s');
  }
}
