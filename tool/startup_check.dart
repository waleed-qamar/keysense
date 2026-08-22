// Verifies the launch-at-sign-in entry without going through the UI.
//
//   dart run tool/startup_check.dart
//
// StartupService depends only on dart:io/ffi/win32, so it runs outside Flutter.
// Note that under `dart run` the executable is dart.exe, so the command written
// here points at the SDK rather than at keysense.exe — that is expected. What
// this checks is the read/write/reconcile logic, not the packaged path.
//
// The entry is always removed again at the end, whatever the outcome.

import 'dart:io';

import 'package:keysense/platform/startup_service.dart';

Future<void> main() async {
  if (!Platform.isWindows) {
    stderr.writeln('Windows only.');
    exit(1);
  }

  const service = RegistryStartupService();
  final failures = <String>[];

  void check(String label, bool ok, [String? detail]) {
    stdout.writeln('${ok ? "PASS" : "FAIL"}  $label${detail == null ? '' : '  ($detail)'}');
    if (!ok) failures.add(label);
  }

  final wasEnabled = await service.isEnabled();
  stdout.writeln('existing entry present: $wasEnabled\n');

  try {
    await service.setEnabled(true);
    check('enabling writes the entry', await service.isEnabled());

    final command = await service.registeredCommand();
    check('command was read back', command != null, command);

    check(
      'command carries the startup flag',
      command != null && command.contains(kStartupFlag),
      'a launch without it would show the window instead of the tray',
    );

    check(
      'executable path is quoted',
      command != null && command.startsWith('"'),
      'unquoted paths with spaces are parsed as several arguments',
    );

    // Reconcile must be a no-op when the entry already matches.
    await service.reconcile();
    check('reconcile leaves a correct entry unchanged',
        await service.registeredCommand() == command);

    // Simulate a stale entry from a previous install location.
    await _writeRaw(r'"C:\Old\Location\keysense.exe" --startup');
    await service.reconcile();
    final repaired = await service.registeredCommand();
    check('reconcile repairs a stale path', repaired == command, repaired);

    await service.setEnabled(false);
    check('disabling removes the entry', !await service.isEnabled());
  } finally {
    // Never leave the developer's machine with a bogus startup entry.
    if (!wasEnabled) await service.setEnabled(false);
  }

  stdout.writeln();
  stdout.writeln(failures.isEmpty
      ? 'All startup checks passed.'
      : 'FAILED: ${failures.join(', ')}');
  exit(failures.isEmpty ? 0 : 1);
}

/// Writes an arbitrary command, standing in for an entry left by an older
/// install.
Future<void> _writeRaw(String command) async {
  final result = await Process.run('reg', [
    'add',
    r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run',
    '/v',
    'KeySense',
    '/t',
    'REG_SZ',
    '/d',
    command,
    '/f',
  ]);
  if (result.exitCode != 0) {
    throw StateError('could not seed a stale entry: ${result.stderr}');
  }
}
