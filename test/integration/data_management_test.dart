import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keysense/capture/aggregation_buffer.dart';
import 'package:keysense/data/data_management.dart';
import 'package:keysense/data/database.dart';
import 'package:keysense/data/statistics_writer.dart';
import 'package:path/path.dart' as p;

void main() {
  late KeySenseDatabase db;
  late StatisticsWriter writer;
  late DataManagement data;
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('keysense_dm');
    db = KeySenseDatabase(NativeDatabase.memory());
    writer = StatisticsWriter(db);
    data = DataManagement(db, dataDir: tmp);
  });

  tearDown(() async {
    await db.close();
    if (tmp.existsSync()) await tmp.delete(recursive: true);
  });

  Future<int> scalar(String sql) async {
    final r = await db.customSelect(sql).getSingle();
    return r.data.values.first as int? ?? 0;
  }

  Future<void> seed(String dateKey, {int presses = 100}) async {
    final appId = await writer.upsertApplication(
      executablePath: r'C:\Apps\a.exe',
      processName: 'a.exe',
      displayName: 'A',
      nowMs: 0,
    );
    final d = AggregationDelta()
      ..totalPresses = presses
      ..characterLikePresses = presses
      ..activeTypingMs = 60000
      ..dailyKeyPresses['KeyA'] = presses
      ..hourlyPresses[10] = presses
      ..chordCounts['Ctrl+KeyC'] = 3;
    d.appDeltas[1] = AppDelta()..totalPresses = presses;

    await writer.flush(
      delta: d,
      dateKey: dateKey,
      resolveApplicationId: (_) async => appId,
    );
  }

  group('export', () {
    test('writes every table and contains no text-bearing fields', () async {
      await seed('2026-08-17');

      final file = await data.exportJson(File(p.join(tmp.path, 'out.json')));
      expect(file.existsSync(), isTrue);

      final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      expect(json['schemaVersion'], 1);
      expect(json['daily_key_counts'], isNotEmpty);
      expect(json['applications'], isNotEmpty);

      // The privacy claim holds structurally rather than by inspection: no
      // exported column can carry typed content, window titles, or key
      // sequences, because the schema has nowhere to put them.
      const banned = [
        'window_title',
        'document',
        'document_name',
        'title',
        'text',
        'clipboard',
        'sequence',
      ];
      final columns = <String>{};
      for (final entry in json.entries) {
        final rows = entry.value;
        if (rows is! List) continue;
        for (final row in rows) {
          if (row is Map<String, dynamic>) columns.addAll(row.keys);
        }
      }
      expect(columns, isNotEmpty, reason: 'export produced no rows to check');
      for (final b in banned) {
        expect(columns.any((col) => col.toLowerCase().contains(b)), isFalse,
            reason: 'exported column matching "$b" in $columns');
      }
    });
  });

  group('delete today', () {
    test('removes only that day and rebuilds lifetime totals', () async {
      await seed('2026-08-16', presses: 60);
      await seed('2026-08-17', presses: 40);

      expect(await scalar('SELECT SUM(press_count) FROM lifetime_key_counts'),
          100);

      await data.delete(DeleteScope.today, dateKey: '2026-08-17');

      expect(await scalar('SELECT SUM(press_count) FROM daily_key_counts'), 60);
      // Lifetime is a denormalization of the dailies, so it must be rebuilt
      // rather than left holding the deleted counts.
      expect(
          await scalar('SELECT SUM(press_count) FROM lifetime_key_counts'), 60);
      expect(await scalar('SELECT COUNT(*) FROM daily_stats'), 1);
    });
  });

  group('delete everything', () {
    test('empties every table and verifies the result', () async {
      await seed('2026-08-16');
      await seed('2026-08-17');

      final result = await data.delete(DeleteScope.everything);
      expect(result.rowsDeleted, greaterThan(0),
          reason: 'the UI reports what was actually removed');

      for (final t in [
        'sessions',
        'session_segments',
        'segment_key_counts',
        'applications',
        'app_daily_stats',
        'daily_key_counts',
        'lifetime_key_counts',
        'daily_stats',
        'hourly_stats',
        'chord_daily_counts',
      ]) {
        expect(await scalar('SELECT COUNT(*) FROM $t'), 0, reason: t);
      }
    });

    test('settings survive a full data deletion', () async {
      await db.into(db.settings).insert(
          SettingsCompanion.insert(key: 'tracking_mode', value: 'standard'));
      await seed('2026-08-17');

      await data.delete(DeleteScope.everything);

      // Deleting statistics must not reset the user's preferences or force
      // them back through onboarding.
      expect(await scalar('SELECT COUNT(*) FROM settings'), 1);
    });
  });
}
