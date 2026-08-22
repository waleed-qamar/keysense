import 'package:drift/drift.dart';

part 'database.g.dart';

/// Applications KeySense has seen typing in.
///
/// Identity is the executable path (TDD §6.2). There is deliberately no
/// window, title, or document dimension anywhere in this schema — the
/// application is the finest grain of attribution the product supports
/// (PRD NG8), so "Microsoft Word — 42,871 keys" is the complete answer.
@DataClassName('ApplicationRow')
class Applications extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get executablePath => text().unique()();
  TextColumn get processName => text()();
  TextColumn get displayName => text()();
  BoolColumn get isExcluded => boolean().withDefault(const Constant(false))();
  IntColumn get firstSeenAt => integer()();
  IntColumn get lastSeenAt => integer()();
}

@DataClassName('SessionRow')
class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// UTC epoch milliseconds.
  IntColumn get startedAt => integer()();
  IntColumn get endedAt => integer().nullable()();

  /// Local date of the session start, `YYYY-MM-DD`. Assigned at write time and
  /// never recomputed, so travelling across timezones cannot rewrite history
  /// (PRD §10.3).
  TextColumn get dateKey => text().withLength(min: 10, max: 10)();

  IntColumn get wallClockMs => integer().withDefault(const Constant(0))();
  IntColumn get activeTypingMs => integer().withDefault(const Constant(0))();
  IntColumn get totalPresses => integer().withDefault(const Constant(0))();
  IntColumn get characterLikePresses =>
      integer().withDefault(const Constant(0))();
  IntColumn get correctionPresses => integer().withDefault(const Constant(0))();

  /// idle · lock · suspend · shutdown · pause · exit · crash
  TextColumn get closeReason => text().nullable()();
}

/// A contiguous run of activity in one application, within one session.
///
/// This table is what lets a session span applications (PRD §10.2) without
/// losing per-application attribution.
@DataClassName('SessionSegmentRow')
class SessionSegments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId =>
      integer().references(Sessions, #id, onDelete: KeyAction.cascade)();

  /// Null in Private mode, where no application is ever written to disk.
  IntColumn get applicationId => integer()
      .nullable()
      .references(Applications, #id, onDelete: KeyAction.cascade)();

  IntColumn get startedAt => integer()();
  IntColumn get endedAt => integer().nullable()();
  TextColumn get dateKey => text().withLength(min: 10, max: 10)();
  IntColumn get activeTypingMs => integer().withDefault(const Constant(0))();
  IntColumn get totalPresses => integer().withDefault(const Constant(0))();
  IntColumn get characterLikePresses =>
      integer().withDefault(const Constant(0))();
  IntColumn get correctionPresses => integer().withDefault(const Constant(0))();
}

@DataClassName('SegmentKeyCountRow')
class SegmentKeyCounts extends Table {
  IntColumn get segmentId =>
      integer().references(SessionSegments, #id, onDelete: KeyAction.cascade)();
  TextColumn get keyId => text()();
  IntColumn get pressCount => integer().withDefault(const Constant(0))();

  /// Auto-repeat events observed while the key was held. Collapsed out of
  /// [pressCount] but retained here so nothing is lost (PRD §9.2).
  IntColumn get repeatCount => integer().withDefault(const Constant(0))();
  IntColumn get holdMsTotal => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {segmentId, keyId};
}

@DataClassName('DailyKeyCountRow')
class DailyKeyCounts extends Table {
  TextColumn get dateKey => text().withLength(min: 10, max: 10)();
  TextColumn get keyId => text()();
  IntColumn get pressCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {dateKey, keyId};
}

/// Denormalized lifetime totals.
///
/// The lifetime heatmap is the product's signature view and must not scan
/// years of [DailyKeyCounts] to render. Written in the same transaction as the
/// daily rows so the two cannot diverge; an invariant test asserts equality.
@DataClassName('LifetimeKeyCountRow')
class LifetimeKeyCounts extends Table {
  TextColumn get keyId => text()();
  IntColumn get pressCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {keyId};
}

@DataClassName('DailyStatRow')
class DailyStats extends Table {
  TextColumn get dateKey => text().withLength(min: 10, max: 10)();
  IntColumn get totalPresses => integer().withDefault(const Constant(0))();
  IntColumn get characterLikePresses =>
      integer().withDefault(const Constant(0))();
  IntColumn get correctionPresses => integer().withDefault(const Constant(0))();
  IntColumn get activeTypingMs => integer().withDefault(const Constant(0))();
  IntColumn get sessionsCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {dateKey};
}

@DataClassName('AppDailyStatRow')
class AppDailyStats extends Table {
  TextColumn get dateKey => text().withLength(min: 10, max: 10)();
  IntColumn get applicationId =>
      integer().references(Applications, #id, onDelete: KeyAction.cascade)();
  IntColumn get totalPresses => integer().withDefault(const Constant(0))();
  IntColumn get characterLikePresses =>
      integer().withDefault(const Constant(0))();
  IntColumn get correctionPresses => integer().withDefault(const Constant(0))();
  IntColumn get activeTypingMs => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {dateKey, applicationId};
}

/// Powers the activity chart without scanning sessions.
@DataClassName('HourlyStatRow')
class HourlyStats extends Table {
  TextColumn get dateKey => text().withLength(min: 10, max: 10)();
  IntColumn get hour => integer()();
  IntColumn get totalPresses => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {dateKey, hour};
}

/// Modifier chord counts, e.g. `Ctrl+KeyC`. Counters only — no ordering, no
/// timing, nothing from which a sequence could be reconstructed.
@DataClassName('ChordDailyCountRow')
class ChordDailyCounts extends Table {
  TextColumn get dateKey => text().withLength(min: 10, max: 10)();
  TextColumn get chordId => text()();
  IntColumn get count => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {dateKey, chordId};
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [
  Applications,
  Sessions,
  SessionSegments,
  SegmentKeyCounts,
  DailyKeyCounts,
  LifetimeKeyCounts,
  DailyStats,
  AppDailyStats,
  HourlyStats,
  ChordDailyCounts,
  Settings,
])
class KeySenseDatabase extends _$KeySenseDatabase {
  KeySenseDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createIndexes();
        },
        // Forward-only and non-destructive (PRD §16). Every shipped version
        // must upgrade cleanly.
        onUpgrade: (m, from, to) async {
          // Refuse rather than attempt a downgrade. An older build has no
          // knowledge of a newer schema, so letting it open the database risks
          // writing rows it cannot represent — silent data loss is worse than
          // a clear refusal to start. This is the only version check the
          // product needs, and it requires no network.
          if (from > to) {
            throw StateError(
              'This database was written by a newer version of KeySense '
              '(schema v$from; this build understands v$to). Install the '
              'current version to continue — your statistics are intact.',
            );
          }
          await _createIndexes();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          // WAL plus NORMAL is the durability point the crash-safety
          // requirement actually needs: a torn write is impossible, and the
          // loss window is bounded by the flush interval (TDD §6.1).
          await customStatement('PRAGMA journal_mode = WAL');
          await customStatement('PRAGMA synchronous = NORMAL');
          await customStatement('PRAGMA busy_timeout = 5000');
        },
      );

  Future<void> _createIndexes() async {
    const statements = [
      'CREATE INDEX IF NOT EXISTS idx_sessions_started '
          'ON sessions (started_at DESC)',
      'CREATE INDEX IF NOT EXISTS idx_sessions_date ON sessions (date_key)',
      'CREATE INDEX IF NOT EXISTS idx_segments_session '
          'ON session_segments (session_id)',
      'CREATE INDEX IF NOT EXISTS idx_segments_app_date '
          'ON session_segments (application_id, date_key)',
    ];
    for (final s in statements) {
      await customStatement(s);
    }
  }
}
