import 'package:drift/drift.dart';

import '../capture/aggregation_buffer.dart';
import '../capture/sessionizer.dart';
import 'database.dart';

/// Persists aggregation deltas and closed sessions (TDD §5.7).
///
/// Every write here is `x = x + delta` inside a single transaction. Two
/// properties follow, and they are what the crash-safety requirement actually
/// needs:
///
/// * A partially applied flush is impossible — the transaction is atomic.
/// * A retried flush is not double-applied — deltas are cleared by the caller
///   only after the commit returns.
class StatisticsWriter {
  StatisticsWriter(this.db);

  final KeySenseDatabase db;

  /// Writes one flush cycle. Throws on failure, leaving the caller's delta
  /// intact so it can be carried into the next attempt.
  Future<void> flush({
    required AggregationDelta delta,
    required String dateKey,
    Future<int?> Function(int slot)? resolveApplicationId,
  }) async {
    if (delta.isEmpty) return;

    // Resolve slots to application rows *before* opening the transaction:
    // upsertApplication runs its own statements and must not nest.
    final appIds = <int, int>{};
    if (resolveApplicationId != null) {
      for (final slot in delta.appDeltas.keys) {
        final id = await resolveApplicationId(slot);
        if (id != null) appIds[slot] = id;
      }
    }

    await db.transaction(() async {
      for (final e in delta.dailyKeyPresses.entries) {
        await db.customStatement(
          'INSERT INTO daily_key_counts (date_key, key_id, press_count) '
          'VALUES (?, ?, ?) '
          'ON CONFLICT (date_key, key_id) DO UPDATE SET '
          'press_count = press_count + excluded.press_count',
          [dateKey, e.key, e.value],
        );
        // Same transaction as the daily row, so lifetime totals can never
        // drift out of agreement with the sum of the dailies.
        await db.customStatement(
          'INSERT INTO lifetime_key_counts (key_id, press_count) '
          'VALUES (?, ?) '
          'ON CONFLICT (key_id) DO UPDATE SET '
          'press_count = press_count + excluded.press_count',
          [e.key, e.value],
        );
      }

      for (final e in delta.hourlyPresses.entries) {
        await db.customStatement(
          'INSERT INTO hourly_stats (date_key, hour, total_presses) '
          'VALUES (?, ?, ?) '
          'ON CONFLICT (date_key, hour) DO UPDATE SET '
          'total_presses = total_presses + excluded.total_presses',
          [dateKey, e.key, e.value],
        );
      }

      for (final e in delta.chordCounts.entries) {
        await db.customStatement(
          'INSERT INTO chord_daily_counts (date_key, chord_id, count) '
          'VALUES (?, ?, ?) '
          'ON CONFLICT (date_key, chord_id) DO UPDATE SET '
          'count = count + excluded.count',
          [dateKey, e.key, e.value],
        );
      }

      await db.customStatement(
        'INSERT INTO daily_stats (date_key, total_presses, '
        'character_like_presses, correction_presses, active_typing_ms, '
        'sessions_count) VALUES (?, ?, ?, ?, ?, 0) '
        'ON CONFLICT (date_key) DO UPDATE SET '
        'total_presses = total_presses + excluded.total_presses, '
        'character_like_presses = character_like_presses + '
        'excluded.character_like_presses, '
        'correction_presses = correction_presses + excluded.correction_presses, '
        'active_typing_ms = active_typing_ms + excluded.active_typing_ms',
        [
          dateKey,
          delta.totalPresses,
          delta.characterLikePresses,
          delta.correctionPresses,
          delta.activeTypingMs,
        ],
      );

      // Per-application counters are written here, on every flush, rather than
      // when a session closes. Writing them at session close meant an
      // application's numbers stayed invisible until the session ended — up to
      // the full idle timeout, or until the app was restarted.
      for (final e in delta.appDeltas.entries) {
        final appId = appIds[e.key];
        if (appId == null) continue;
        final d = e.value;
        await db.customStatement(
          'INSERT INTO app_daily_stats (date_key, application_id, '
          'total_presses, character_like_presses, correction_presses, '
          'active_typing_ms) VALUES (?, ?, ?, ?, ?, ?) '
          'ON CONFLICT (date_key, application_id) DO UPDATE SET '
          'total_presses = total_presses + excluded.total_presses, '
          'character_like_presses = character_like_presses + '
          'excluded.character_like_presses, '
          'correction_presses = correction_presses + '
          'excluded.correction_presses, '
          'active_typing_ms = active_typing_ms + excluded.active_typing_ms',
          [
            dateKey,
            appId,
            d.totalPresses,
            d.characterLikePresses,
            d.correctionPresses,
            d.activeTypingMs,
          ],
        );
      }
    });
  }

  /// Persists a closed session, its segments, and their key counts.
  ///
  /// [resolveApplicationId] maps a native app slot to an application row,
  /// returning null in Private mode.
  Future<int> persistSession(
    ClosedSession session, {
    required String dateKey,
    required Future<int?> Function(int slot) resolveApplicationId,
  }) async {
    return db.transaction(() async {
      final sessionId = await db.into(db.sessions).insert(
            SessionsCompanion.insert(
              startedAt: session.startedAtMs,
              endedAt: Value(session.endedAtMs),
              dateKey: dateKey,
              wallClockMs: Value(session.wallClockMs),
              activeTypingMs: Value(session.activeTypingMs),
              totalPresses: Value(session.totalPresses),
              characterLikePresses: Value(session.characterLikePresses),
              correctionPresses: Value(session.correctionPresses),
              closeReason: Value(session.reason.storageValue),
            ),
          );

      for (final seg in session.segments) {
        final appId = seg.applicationSlot == null
            ? null
            : await resolveApplicationId(seg.applicationSlot!);

        final segmentId = await db.into(db.sessionSegments).insert(
              SessionSegmentsCompanion.insert(
                sessionId: sessionId,
                applicationId: Value(appId),
                startedAt: seg.startedAtMs,
                endedAt: Value(seg.endedAtMs),
                dateKey: dateKey,
                activeTypingMs: Value(seg.activeTypingMs),
                totalPresses: Value(seg.totalPresses),
                characterLikePresses: Value(seg.characterLikePresses),
                correctionPresses: Value(seg.correctionPresses),
              ),
            );

        await db.batch((b) {
          b.insertAll(
            db.segmentKeyCounts,
            [
              for (final e in seg.keyPresses.entries)
                SegmentKeyCountsCompanion.insert(
                  segmentId: segmentId,
                  keyId: e.key,
                  pressCount: Value(e.value),
                  repeatCount: Value(seg.keyRepeats[e.key] ?? 0),
                  holdMsTotal: Value(seg.keyHoldMs[e.key] ?? 0),
                ),
            ],
          );
        });

        // NOTE: app_daily_stats is deliberately NOT written here. It is
        // maintained incrementally by flush() so per-application numbers appear
        // while typing rather than only after a session closes. Writing it in
        // both places would double-count.
      }

      await db.customStatement(
        'INSERT INTO daily_stats (date_key, sessions_count) VALUES (?, 1) '
        'ON CONFLICT (date_key) DO UPDATE SET '
        'sessions_count = sessions_count + 1',
        [dateKey],
      );

      return sessionId;
    });
  }

  /// Interns an application by executable path, updating `last_seen_at`.
  Future<int> upsertApplication({
    required String executablePath,
    required String processName,
    required String displayName,
    required int nowMs,
  }) async {
    final existing = await (db.select(db.applications)
          ..where((t) => t.executablePath.equals(executablePath)))
        .getSingleOrNull();

    if (existing != null) {
      await (db.update(db.applications)..where((t) => t.id.equals(existing.id)))
          .write(ApplicationsCompanion(lastSeenAt: Value(nowMs)));
      return existing.id;
    }

    return db.into(db.applications).insert(
          ApplicationsCompanion.insert(
            executablePath: executablePath,
            processName: processName,
            displayName: displayName,
            firstSeenAt: nowMs,
            lastSeenAt: nowMs,
          ),
        );
  }

  /// Closes sessions left open by an unclean shutdown (TDD §8.4).
  ///
  /// Called at startup: any session with no `ended_at` is attributed to a
  /// crash and closed at its last known activity, so history stays explainable
  /// rather than containing a session that never ended.
  Future<int> closeOrphanedSessions() async {
    final orphans = await (db.select(db.sessions)
          ..where((t) => t.endedAt.isNull()))
        .get();

    for (final s in orphans) {
      await (db.update(db.sessions)..where((t) => t.id.equals(s.id))).write(
        SessionsCompanion(
          endedAt: Value(s.startedAt + s.wallClockMs),
          closeReason: const Value('crash'),
        ),
      );
    }
    return orphans.length;
  }
}
