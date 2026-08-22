import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_test/flutter_test.dart';
import 'package:keysense/capture/aggregation_buffer.dart';
import 'package:keysense/capture/capture_pipeline.dart';
import 'package:keysense/capture/raw_record.dart';
import 'package:keysense/capture/sessionizer.dart';
import 'package:keysense/core/clock.dart';
import 'package:keysense/data/database.dart';
import 'package:keysense/data/statistics_writer.dart';
import 'package:keysense/domain/tracking.dart';

const vkA = 0x41;
const vkSpace = 0x20;
const vkBackspace = 0x08;

void main() {
  late KeySenseDatabase db;
  late StatisticsWriter writer;

  setUp(() {
    db = KeySenseDatabase(NativeDatabase.memory());
    writer = StatisticsWriter(db);
  });

  tearDown(() => db.close());

  Future<int> scalar(String sql) async {
    final r = await db.customSelect(sql).getSingle();
    return r.data.values.first as int? ?? 0;
  }

  test('foreign keys are enforced', () async {
    final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(fk.data.values.first, 1);
  });

  test('a file-backed database opens in WAL mode', () async {
    // In-memory databases cannot use WAL, so this must be checked against a
    // real file — which is the production path regardless.
    final dir = await Directory.systemTemp.createTemp('keysense_test');
    final file = File(p.join(dir.path, 'keysense.db'));
    final fileDb = KeySenseDatabase(NativeDatabase(file));
    try {
      final journal =
          await fileDb.customSelect('PRAGMA journal_mode').getSingle();
      expect(journal.data.values.first, 'wal');

      final sync = await fileDb.customSelect('PRAGMA synchronous').getSingle();
      expect(sync.data.values.first, 1, reason: 'NORMAL');
    } finally {
      await fileDb.close();
      await dir.delete(recursive: true);
    }
  });

  group('additive flush semantics', () {
    test('repeated flushes accumulate rather than overwrite', () async {
      final d1 = AggregationDelta()
        ..totalPresses = 10
        ..characterLikePresses = 8
        ..correctionPresses = 2
        ..activeTypingMs = 5000
        ..dailyKeyPresses['KeyA'] = 6
        ..dailyKeyPresses['Space'] = 4
        ..hourlyPresses[9] = 10;

      await writer.flush(delta: d1, dateKey: '2026-08-17');

      final d2 = AggregationDelta()
        ..totalPresses = 5
        ..characterLikePresses = 5
        ..activeTypingMs = 2000
        ..dailyKeyPresses['KeyA'] = 5
        ..hourlyPresses[9] = 5;

      await writer.flush(delta: d2, dateKey: '2026-08-17');

      expect(
        await scalar("SELECT press_count FROM daily_key_counts "
            "WHERE key_id = 'KeyA'"),
        11,
      );
      expect(
        await scalar('SELECT total_presses FROM daily_stats'),
        15,
      );
      expect(
        await scalar('SELECT active_typing_ms FROM daily_stats'),
        7000,
      );
      expect(await scalar('SELECT total_presses FROM hourly_stats'), 15);
    });

    test('lifetime totals always equal the sum of daily totals', () async {
      for (var day = 1; day <= 5; day++) {
        await writer.flush(
          delta: AggregationDelta()
            ..totalPresses = 100
            ..dailyKeyPresses['KeyA'] = 60
            ..dailyKeyPresses['Space'] = 40,
          dateKey: '2026-08-0$day',
        );
      }

      final lifetime =
          await scalar('SELECT SUM(press_count) FROM lifetime_key_counts');
      final daily =
          await scalar('SELECT SUM(press_count) FROM daily_key_counts');
      expect(lifetime, daily);
      expect(lifetime, 500);
    });

    test('an empty delta writes nothing', () async {
      await writer.flush(delta: AggregationDelta(), dateKey: '2026-08-17');
      expect(await scalar('SELECT COUNT(*) FROM daily_stats'), 0);
    });
  });

  group('session persistence', () {
    test('a session and its segments round-trip with correct totals', () async {
      final buffer = AggregationBuffer();
      final closed = <ClosedSession>[];
      final sessionizer = Sessionizer(
        buffer: buffer,
        onSessionClosed: closed.add,
      );
      final pipeline = CapturePipeline(
        buffer: buffer,
        sessionizer: sessionizer,
        wallClock: FakeClock(),
        wallClockOffsetMs: 0,
      );

      pipeline.process([RawRecord.foreground(slot: 1, timestampMs: 0)]);
      for (final (vk, ts) in [(vkA, 100), (vkSpace, 200), (vkA, 300)]) {
        pipeline.process([
          RawRecord.keyDown(virtualKey: vk, timestampMs: ts),
          RawRecord.keyUp(virtualKey: vk, timestampMs: ts + 50),
        ]);
      }
      pipeline.process([RawRecord.foreground(slot: 2, timestampMs: 400)]);
      pipeline.process([
        RawRecord.keyDown(virtualKey: vkBackspace, timestampMs: 500),
        RawRecord.keyUp(virtualKey: vkBackspace, timestampMs: 550),
      ]);
      sessionizer.close(SessionCloseReason.exit, 600);

      final appIds = <int, int>{};
      for (final slot in [1, 2]) {
        appIds[slot] = await writer.upsertApplication(
          executablePath: r'C:\Apps\app' '$slot.exe',
          processName: 'app$slot.exe',
          displayName: 'App $slot',
          nowMs: 0,
        );
      }

      final id = await writer.persistSession(
        closed.single,
        dateKey: '2026-08-17',
        resolveApplicationId: (slot) async => appIds[slot],
      );

      final row = await (db.select(db.sessions)..where((t) => t.id.equals(id)))
          .getSingle();
      expect(row.totalPresses, 4);
      expect(row.characterLikePresses, 3);
      expect(row.correctionPresses, 1);
      expect(row.closeReason, 'exit');

      final segs = await (db.select(db.sessionSegments)
            ..where((t) => t.sessionId.equals(id)))
          .get();
      expect(segs, hasLength(2));
      expect(segs.fold(0, (a, s) => a + s.totalPresses), row.totalPresses);

      // PRD §8.7: session totals equal the sum of their segments.
      expect(
        await scalar('SELECT SUM(total_presses) FROM session_segments'),
        4,
      );
      expect(
        await scalar('SELECT SUM(press_count) FROM segment_key_counts'),
        4,
      );
    });

    test('per-app stats appear from a flush, without any session closing',
        () async {
      // Regression: app_daily_stats used to be written only by persistSession,
      // so an application's numbers stayed invisible for the whole session —
      // up to the idle timeout, or until the app was restarted.
      final appId = await writer.upsertApplication(
        executablePath: r'C:\Apps\code.exe',
        processName: 'code.exe',
        displayName: 'Code',
        nowMs: 0,
      );

      final delta = AggregationDelta()
        ..totalPresses = 40
        ..characterLikePresses = 36
        ..correctionPresses = 4
        ..activeTypingMs = 8000
        ..dailyKeyPresses['KeyA'] = 40;
      delta.appDeltas[7] = AppDelta()
        ..totalPresses = 40
        ..characterLikePresses = 36
        ..correctionPresses = 4
        ..activeTypingMs = 8000;

      await writer.flush(
        delta: delta,
        dateKey: '2026-08-17',
        resolveApplicationId: (slot) async => slot == 7 ? appId : null,
      );

      expect(await scalar('SELECT COUNT(*) FROM sessions'), 0,
          reason: 'no session has closed');
      expect(await scalar('SELECT total_presses FROM app_daily_stats'), 40,
          reason: 'per-app numbers must be visible while still typing');
      expect(await scalar('SELECT active_typing_ms FROM app_daily_stats'), 8000);
    });

    test('repeated flushes accumulate per-app stats additively', () async {
      final appId = await writer.upsertApplication(
        executablePath: r'C:\Apps\word.exe',
        processName: 'word.exe',
        displayName: 'Word',
        nowMs: 0,
      );

      for (var i = 0; i < 3; i++) {
        final d = AggregationDelta()
          ..totalPresses = 50
          ..dailyKeyPresses['KeyA'] = 50;
        d.appDeltas[1] = AppDelta()..totalPresses = 50;
        await writer.flush(
          delta: d,
          dateKey: '2026-08-17',
          resolveApplicationId: (_) async => appId,
        );
      }

      expect(await scalar('SELECT total_presses FROM app_daily_stats'), 150);
    });

    test('persistSession does not double-count per-app stats', () async {
      // flush() owns app_daily_stats now; persistSession must not also write it.
      final appId = await writer.upsertApplication(
        executablePath: r'C:\Apps\word.exe',
        processName: 'word.exe',
        displayName: 'Word',
        nowMs: 0,
      );

      final d = AggregationDelta()
        ..totalPresses = 50
        ..dailyKeyPresses['KeyA'] = 50;
      d.appDeltas[1] = AppDelta()..totalPresses = 50;
      await writer.flush(
        delta: d,
        dateKey: '2026-08-17',
        resolveApplicationId: (_) async => appId,
      );

      final seg = SegmentCounters(applicationSlot: 1, startedAtMs: 0)
        ..endedAtMs = 100
        ..totalPresses = 50
        ..keyPresses['KeyA'] = 50;

      await writer.persistSession(
        ClosedSession(
          startedAtMs: 0,
          endedAtMs: 100,
          reason: SessionCloseReason.idle,
          segments: [seg],
          totalPresses: 50,
          characterLikePresses: 45,
          correctionPresses: 5,
          activeTypingMs: 10000,
        ),
        dateKey: '2026-08-17',
        resolveApplicationId: (_) async => appId,
      );

      expect(await scalar('SELECT total_presses FROM app_daily_stats'), 50,
          reason: 'the session close must not re-add what the flush wrote');
      expect(await scalar('SELECT sessions_count FROM daily_stats'), 1);
    });

    test('private mode writes a segment with no application', () async {
      final seg = SegmentCounters(applicationSlot: null, startedAtMs: 0)
        ..endedAtMs = 100
        ..totalPresses = 10
        ..keyPresses['KeyA'] = 10;

      await writer.persistSession(
        ClosedSession(
          startedAtMs: 0,
          endedAtMs: 100,
          reason: SessionCloseReason.exit,
          segments: [seg],
          totalPresses: 10,
          characterLikePresses: 10,
          correctionPresses: 0,
          activeTypingMs: 1000,
        ),
        dateKey: '2026-08-17',
        resolveApplicationId: (_) async =>
            fail('private mode must not resolve an application'),
      );

      final s = await db.select(db.sessionSegments).getSingle();
      expect(s.applicationId, isNull);
      expect(await scalar('SELECT COUNT(*) FROM app_daily_stats'), 0);
    });
  });

  group('applications', () {
    test('upsert is idempotent by executable path', () async {
      final a = await writer.upsertApplication(
        executablePath: r'C:\Apps\code.exe',
        processName: 'code.exe',
        displayName: 'VS Code',
        nowMs: 100,
      );
      final b = await writer.upsertApplication(
        executablePath: r'C:\Apps\code.exe',
        processName: 'code.exe',
        displayName: 'VS Code',
        nowMs: 500,
      );
      expect(a, b);
      expect(await scalar('SELECT COUNT(*) FROM applications'), 1);

      final row = await db.select(db.applications).getSingle();
      expect(row.lastSeenAt, 500);
      expect(row.firstSeenAt, 100);
    });
  });

  group('crash recovery — TDD §8.4', () {
    test('orphaned sessions are closed and marked', () async {
      await db.into(db.sessions).insert(SessionsCompanion.insert(
            startedAt: 1000,
            dateKey: '2026-08-17',
            wallClockMs: const Value(5000),
          ));

      expect(await writer.closeOrphanedSessions(), 1);

      final s = await db.select(db.sessions).getSingle();
      expect(s.endedAt, 6000);
      expect(s.closeReason, 'crash');
    });
  });

  group('deletion — PRD §12.2', () {
    test('deleting an application cascades to its statistics', () async {
      final appId = await writer.upsertApplication(
        executablePath: r'C:\Apps\x.exe',
        processName: 'x.exe',
        displayName: 'X',
        nowMs: 0,
      );
      final seg = SegmentCounters(applicationSlot: 1, startedAtMs: 0)
        ..endedAtMs = 10
        ..totalPresses = 5
        ..keyPresses['KeyA'] = 5;
      await writer.persistSession(
        ClosedSession(
          startedAtMs: 0,
          endedAtMs: 10,
          reason: SessionCloseReason.exit,
          segments: [seg],
          totalPresses: 5,
          characterLikePresses: 5,
          correctionPresses: 0,
          activeTypingMs: 1000,
        ),
        dateKey: '2026-08-17',
        resolveApplicationId: (_) async => appId,
      );

      // app_daily_stats is flush-owned, so seed it the way production does.
      final d = AggregationDelta()
        ..totalPresses = 5
        ..dailyKeyPresses['KeyA'] = 5;
      d.appDeltas[1] = AppDelta()..totalPresses = 5;
      await writer.flush(
        delta: d,
        dateKey: '2026-08-17',
        resolveApplicationId: (_) async => appId,
      );

      expect(await scalar('SELECT COUNT(*) FROM app_daily_stats'), 1);
      await (db.delete(db.applications)..where((t) => t.id.equals(appId))).go();

      expect(await scalar('SELECT COUNT(*) FROM app_daily_stats'), 0);
      expect(await scalar('SELECT COUNT(*) FROM session_segments'), 0);
      expect(await scalar('SELECT COUNT(*) FROM segment_key_counts'), 0,
          reason: 'segment key counts must cascade too');
    });
  });
}
