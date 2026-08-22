import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:keysense_win32/keysense_win32.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../capture/collector.dart';
import '../core/app_log.dart';
import '../platform/tray_service.dart';
import '../data/data_management.dart';
import '../data/database.dart';
import '../data/settings_repository.dart';
import '../data/statistics_reader.dart';
import '../data/statistics_writer.dart';
import '../domain/tracking.dart';
import '../platform/startup_service.dart';
import '../platform/window_service.dart';

/// Resolved once at startup so Diagnostics and the Privacy screen can report
/// the real database location rather than a guess.
class AppPaths {
  const AppPaths({required this.dataDir, required this.databaseFile});
  final Directory dataDir;
  final File databaseFile;
}

final appPathsProvider = Provider<AppPaths>((_) => throw UnimplementedError());
final databaseProvider =
    Provider<KeySenseDatabase>((_) => throw UnimplementedError());
final nativeProvider =
    Provider<KeySenseNative>((_) => throw UnimplementedError());
final collectorProvider = Provider<Collector>((_) => throw UnimplementedError());

final trayServiceProvider =
    Provider<TrayService>((_) => throw UnimplementedError());
final windowServiceProvider =
    Provider<WindowService>((_) => throw UnimplementedError());

final settingsProvider = Provider<SettingsRepository>(
    (ref) => SettingsRepository(ref.watch(databaseProvider)));
final statisticsReaderProvider = Provider<StatisticsReader>(
    (ref) => StatisticsReader(ref.watch(databaseProvider)));
final statisticsWriterProvider = Provider<StatisticsWriter>(
    (ref) => StatisticsWriter(ref.watch(databaseProvider)));

final startupServiceProvider =
    Provider<StartupService>((_) => const RegistryStartupService());

final dataManagementProvider = Provider<DataManagement>((ref) => DataManagement(
      ref.watch(databaseProvider),
      dataDir: ref.watch(appPathsProvider).dataDir,
    ));

/// Live capture state, pushed once per second.
final liveSnapshotProvider = StreamProvider<LiveSnapshot>(
    (ref) => ref.watch(collectorProvider).live);

/// Currently selected analytics range, shared across screens.
final rangeProvider = StateProvider<StatsRange>((_) => StatsRange.today);

/// Bumped after every flush so read-side providers refetch. Simpler and more
/// predictable than watching drift streams across a background isolate, and a
/// 5-second cadence is well inside what a dashboard needs.
final refreshTickProvider = StateProvider<int>((_) => 0);

final dashboardSummaryProvider = FutureProvider.autoDispose((ref) {
  ref.watch(refreshTickProvider);
  return ref.watch(statisticsReaderProvider).dashboardSummary(
        ref.watch(rangeProvider),
      );
});

final keyCountsProvider = FutureProvider.autoDispose((ref) {
  ref.watch(refreshTickProvider);
  return ref
      .watch(statisticsReaderProvider)
      .keyCounts(ref.watch(rangeProvider));
});

final hourlyActivityProvider = FutureProvider.autoDispose((ref) {
  ref.watch(refreshTickProvider);
  return ref
      .watch(statisticsReaderProvider)
      .hourlyActivity(ref.watch(rangeProvider));
});

final applicationsProvider = FutureProvider.autoDispose((ref) {
  ref.watch(refreshTickProvider);
  return ref
      .watch(statisticsReaderProvider)
      .applications(ref.watch(rangeProvider));
});

final topChordsProvider = FutureProvider.autoDispose((ref) {
  ref.watch(refreshTickProvider);
  return ref
      .watch(statisticsReaderProvider)
      .topChords(ref.watch(rangeProvider));
});

final sessionsProvider = FutureProvider.autoDispose((ref) {
  ref.watch(refreshTickProvider);
  return ref
      .watch(statisticsReaderProvider)
      .sessions(ref.watch(rangeProvider));
});

final recentSessionsProvider = FutureProvider.autoDispose((ref) {
  ref.watch(refreshTickProvider);
  return ref
      .watch(statisticsReaderProvider)
      .sessions(ref.watch(rangeProvider), limit: 5);
});

final lifetimeTotalProvider = FutureProvider.autoDispose((ref) {
  ref.watch(refreshTickProvider);
  return ref.watch(statisticsReaderProvider).lifetimeTotal();
});

final daysTrackedProvider = FutureProvider.autoDispose((ref) {
  ref.watch(refreshTickProvider);
  return ref.watch(statisticsReaderProvider).daysTracked();
});

final nativeStatsProvider = StreamProvider.autoDispose<NativeStats>((ref) async* {
  final native = ref.watch(nativeProvider);
  yield native.stats();
  await for (final _
      in Stream.periodic(const Duration(seconds: 1))) {
    yield native.stats();
  }
});

/// Theme mode: 'system' | 'dark' | 'light'.
final themeModeProvider = StateProvider<String>((_) => 'dark');

/// Whether onboarding still needs to run.
final onboardingCompleteProvider = StateProvider<bool>((_) => false);

/// Builds the full dependency graph. Called once from `main`.
Future<List<Override>> buildOverrides() async {
  // getApplicationSupportDirectory already returns %APPDATA%\<Company>\<Product>
  // on Windows, so it is app-specific as-is. Appending another folder name
  // produced a triple-nested KeySense\KeySense\KeySense path.
  final dataDir = await getApplicationSupportDirectory();
  if (!dataDir.existsSync()) dataDir.createSync(recursive: true);

  // Logging starts as early as the data directory exists, so a failure in any
  // step below leaves a trail even if the process dies outright.
  await AppLog.initialize(dataDir);
  AppLog.write('paths: ${dataDir.path}');

  final dbFile = File(p.join(dataDir.path, 'keysense.db'));
  await _migrateLegacyDataDir(dataDir, dbFile);
  AppLog.write('ok: data directory');

  // SQLite runs on its own isolate: the pipeline work is microseconds, but a
  // flush must never land on the UI thread.
  final db = KeySenseDatabase(
    NativeDatabase.createInBackground(dbFile),
  );

  // Force the SQLite library to load and the schema to open now, while the
  // failure is still attributable. Deferring it to the first UI query turned a
  // missing or unloadable sqlite3.dll into an unexplained crash several screens
  // later.
  await db.customSelect('SELECT 1').get();
  AppLog.write('ok: database opened (schema v${db.schemaVersion})');

  // The plugin ships as a separate DLL alongside the executable rather than
  // being linked into the runner, so it must be opened by name.
  final native = KeySenseNative.open();
  AppLog.write('ok: native library loaded (qpc ${native.qpcFrequency} Hz)');

  final settings = SettingsRepository(db);
  final writer = StatisticsWriter(db);

  final collector = Collector(
    native: native,
    writer: writer,
    settings: settings,
  );
  await collector.initialize();
  AppLog.write('ok: collector initialised');

  return [
    appPathsProvider.overrideWithValue(
        AppPaths(dataDir: dataDir, databaseFile: dbFile)),
    databaseProvider.overrideWithValue(db),
    nativeProvider.overrideWithValue(native),
    collectorProvider.overrideWithValue(collector),
  ];
}

/// Convenience accessor used by controls that change tracking state.
extension CollectorActions on WidgetRef {
  Future<void> setTrackingMode(TrackingMode mode) =>
      read(collectorProvider).setMode(mode);
}


/// Moves data written before the executable carried real version metadata.
///
/// `path_provider` derives the support directory from the exe's
/// CompanyName/ProductName. Those were Flutter's `com.example` placeholders in
/// early builds, so setting real metadata relocates the whole directory and
/// would otherwise look to the user like their statistics had vanished.
///
/// Runs once: it only acts when the new location has no database and the old
/// one does.
Future<void> _migrateLegacyDataDir(Directory dataDir, File dbFile) async {
  if (dbFile.existsSync()) return;

  final appData = Platform.environment['APPDATA'];
  if (appData == null) return;

  // Ordered newest-scheme-first: the triple-nested path came from a build that
  // appended a redundant folder name, the com.example path from builds before
  // the executable carried real version metadata.
  final candidates = [
    Directory(p.join(dataDir.path, 'KeySense')),
    Directory(p.join(appData, 'com.example', 'keysense', 'KeySense')),
  ];
  final legacy = candidates.firstWhere(
    (d) => d.existsSync() &&
        File(p.join(d.path, 'keysense.db')).existsSync(),
    orElse: () => Directory(''),
  );
  if (legacy.path.isEmpty) return;

  for (final entity in legacy.listSync()) {
    if (entity is! File) continue;
    final target = File(p.join(dataDir.path, p.basename(entity.path)));
    if (target.existsSync()) continue;
    try {
      await entity.copy(target.path);
    } catch (_) {
      // A locked WAL sidecar is not worth failing startup over; the database
      // itself carries the committed data.
    }
  }
}
