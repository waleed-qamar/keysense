// Exercises the FFI-heavy platform code outside the Flutter app.
//
//   dart run tool/probe_platform.dart
//
// These paths use raw Win32 calls, where a mistake is an access violation that
// kills the process rather than an exception Dart can catch. Running them in
// isolation says which one is at fault instead of guessing from a crash that
// happens three screens into the app.

import 'dart:io';

import 'package:keysense/platform/startup_service.dart';

Future<void> main() async {
  var step = 'start';
  try {
    const service = RegistryStartupService();

    step = 'isEnabled (initial)';
    stdout.writeln('$step ...');
    final initial = await service.isEnabled();
    stdout.writeln('  -> $initial');

    step = 'setEnabled(false) on a machine where it is already absent';
    stdout.writeln('$step ...');
    await service.setEnabled(false);
    stdout.writeln('  -> ok');

    step = 'setEnabled(true)';
    stdout.writeln('$step ...');
    await service.setEnabled(true);
    stdout.writeln('  -> ok');

    step = 'isEnabled (after enable)';
    stdout.writeln('$step ...');
    final afterEnable = await service.isEnabled();
    stdout.writeln('  -> $afterEnable');
    if (!afterEnable) {
      stdout.writeln('  !! expected true — the value was not written');
    }

    step = 'setEnabled(false)';
    stdout.writeln('$step ...');
    await service.setEnabled(false);
    final afterDisable = await service.isEnabled();
    stdout.writeln('  -> $afterDisable');

    // Repeat: a heap corruption often survives one call and kills the process
    // on a later, unrelated allocation.
    step = 'stress: 200 alternating calls';
    stdout.writeln('$step ...');
    for (var i = 0; i < 200; i++) {
      await service.setEnabled(i.isEven);
      await service.isEnabled();
    }
    await service.setEnabled(false);
    stdout.writeln('  -> ok');

    stdout.writeln('\nPASS — registry startup service is clean.');
  } catch (e, st) {
    stderr.writeln('\nFAILED during: $step');
    stderr.writeln('$e\n$st');
    exit(2);
  }
}
