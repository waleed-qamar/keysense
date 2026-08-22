import 'dart:convert';
import 'dart:io';

import 'database.dart';

/// Scope of a deletion request.
enum DeleteScope { today, allApplications, everything }

class DeletionResult {
  const DeletionResult(this.rowsDeleted, this.tablesCleared);
  final int rowsDeleted;
  final List<String> tablesCleared;
}

/// Export and deletion — the two capabilities the Privacy screen presents as
/// rights rather than features (PRD §12.2).
class DataManagement {
  DataManagement(this.db, {required this.dataDir});

  final KeySenseDatabase db;
  final Directory dataDir;

  static const _allTables = [
    'segment_key_counts',
    'session_segments',
    'sessions',
    'app_daily_stats',
    'daily_key_counts',
    'lifetime_key_counts',
    'daily_stats',
    'hourly_stats',
    'chord_daily_counts',
    'applications',
  ];

  Future<int> databaseSizeBytes() async {
    final row = await db
        .customSelect('SELECT page_count * page_size AS s '
            'FROM pragma_page_count(), pragma_page_size()')
        .getSingle();
    return row.read<int>('s');
  }

  /// Writes every statistic KeySense holds as JSON.
  ///
  /// Data portability, not a reporting feature — so it is deliberately a dump
  /// of the tables rather than a curated report. Contains statistics and
  /// application names only; there is no typed text anywhere in the schema to
  /// leak.
  Future<File> exportJson(File target) async {
    Future<List<Map<String, Object?>>> dump(String table) async {
      final rows = await db.customSelect('SELECT * FROM $table').get();
      return rows.map((r) => r.data).toList();
    }

    final payload = <String, Object?>{
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'schemaVersion': db.schemaVersion,
      'note': 'KeySense stores derived counters only. No typed text, window '
          'titles, clipboard contents, or key sequences exist in this file.',
      for (final t in _allTables) t: await dump(t),
    };

    await target.parent.create(recursive: true);
    await target.writeAsString(
        const JsonEncoder.withIndent('  ').convert(payload));
    return target;
  }

  /// Deletes statistics for the given scope and reports what was actually
  /// removed, so the UI can state the outcome rather than assume it.
  Future<DeletionResult> delete(DeleteScope scope, {String? dateKey}) async {
    var deleted = 0;
    final cleared = <String>[];

    // customUpdate reports affected rows, so the UI can state what was
    // actually removed rather than assuming the delete did anything.
    Future<void> wipe(String table, {String? where}) async {
      deleted += await db.customUpdate(
        'DELETE FROM $table${where == null ? '' : ' WHERE $where'}',
        updates: const {},
      );
      cleared.add(table);
    }

    await db.transaction(() async {
      switch (scope) {
        case DeleteScope.today:
          final key = dateKey ?? _todayKey();
          for (final t in [
            'daily_key_counts',
            'daily_stats',
            'hourly_stats',
            'chord_daily_counts',
            'app_daily_stats',
            'sessions',
          ]) {
            await wipe(t, where: "date_key = '$key'");
          }
          // Lifetime totals are a denormalization of the dailies, so they must
          // be rebuilt rather than left holding the deleted counts.
          await _rebuildLifetime();

        case DeleteScope.allApplications:
          // Cascades to app_daily_stats and session_segments.
          await wipe('applications');
          cleared.add('app_daily_stats');

        case DeleteScope.everything:
          for (final t in _allTables) {
            await wipe(t);
          }
      }
    });

    // Reclaim the pages so "deleted" means gone from the file, not just
    // unreferenced within it.
    await db.customStatement('VACUUM');

    if (scope == DeleteScope.everything) {
      await _assertEmpty();
    }
    return DeletionResult(deleted, cleared);
  }

  Future<void> _rebuildLifetime() async {
    await db.customStatement('DELETE FROM lifetime_key_counts');
    await db.customStatement(
      'INSERT INTO lifetime_key_counts (key_id, press_count) '
      'SELECT key_id, SUM(press_count) FROM daily_key_counts GROUP BY key_id',
    );
  }

  /// Verifies a full deletion actually emptied every table, so the UI reports
  /// a checked outcome rather than a hopeful one.
  Future<void> _assertEmpty() async {
    for (final t in _allTables) {
      final row =
          await db.customSelect('SELECT COUNT(*) c FROM $t').getSingle();
      final count = row.read<int>('c');
      if (count != 0) {
        throw StateError('deletion left $count rows in $t');
      }
    }
  }

  static String _todayKey() {
    final d = DateTime.now();
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }
}
