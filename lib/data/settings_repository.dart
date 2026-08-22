import 'dart:convert';


import '../domain/tracking.dart';
import 'database.dart';

/// Key-value settings backed by the `settings` table.
class SettingsRepository {
  SettingsRepository(this.db);

  final KeySenseDatabase db;

  static const _kTrackingMode = 'tracking_mode';
  static const _kIdleTimeoutMs = 'idle_timeout_ms';
  static const _kExcludedPaths = 'excluded_paths';
  static const _kOnboardingComplete = 'onboarding_complete';
  static const _kAutostart = 'autostart';
  static const _kThemeMode = 'theme_mode';
  static const _kStartMinimized = 'start_minimized';

  Future<String?> _get(String key) async {
    final row = await (db.select(db.settings)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> _set(String key, String value) => db
      .into(db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  Future<TrackingMode> trackingMode() async {
    final v = await _get(_kTrackingMode);
    return TrackingMode.values.firstWhere(
      (m) => m.name == v,
      orElse: () => TrackingMode.standard,
    );
  }

  Future<void> setTrackingMode(TrackingMode m) => _set(_kTrackingMode, m.name);

  Future<Duration> idleTimeout() async {
    final v = int.tryParse(await _get(_kIdleTimeoutMs) ?? '');
    return Duration(milliseconds: v ?? 120000);
  }

  Future<void> setIdleTimeout(Duration d) =>
      _set(_kIdleTimeoutMs, d.inMilliseconds.toString());

  Future<Set<String>> excludedPaths() async {
    final v = await _get(_kExcludedPaths);
    if (v == null || v.isEmpty) return {};
    return (jsonDecode(v) as List).cast<String>().toSet();
  }

  Future<void> setExcludedPaths(Set<String> paths) =>
      _set(_kExcludedPaths, jsonEncode(paths.toList()));

  Future<bool> onboardingComplete() async =>
      (await _get(_kOnboardingComplete)) == 'true';

  Future<void> setOnboardingComplete(bool v) =>
      _set(_kOnboardingComplete, v.toString());

  Future<bool> autostart() async => (await _get(_kAutostart)) == 'true';
  Future<void> setAutostart(bool v) => _set(_kAutostart, v.toString());

  Future<bool> startMinimized() async =>
      (await _get(_kStartMinimized)) == 'true';
  Future<void> setStartMinimized(bool v) =>
      _set(_kStartMinimized, v.toString());

  /// 'system' | 'dark' | 'light'
  Future<String> themeMode() async => (await _get(_kThemeMode)) ?? 'dark';
  Future<void> setThemeMode(String v) => _set(_kThemeMode, v);
}
