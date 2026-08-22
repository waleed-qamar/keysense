// Smoke-checks the native capture layer outside the Flutter app.
//
//   dart run tool/native_smoke.dart [seconds]
//
// Starts the capture thread, drains for a while, and reports what it saw. Type
// anywhere on the desktop while it runs — presses should appear in the counts.
// This is the fastest way to confirm the hook is genuinely installed, and it is
// the harness the Milestone 1 soak extends.

import 'dart:async';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:keysense_win32/keysense_win32.dart';
import 'package:win32/win32.dart';

const _dllCandidates = [
  r'build\windows\x64\runner\Debug\keysense_win32.dll',
  r'build\windows\x64\runner\Release\keysense_win32.dll',
];

/// Injects a short burst of F13-F24 key presses via SendInput.
///
/// These virtual keys exist in the Windows keyboard model but not on physical
/// keyboards, and essentially no application binds them — so the burst
/// exercises the capture path without typing anything into whatever window
/// happens to be focused.
///
/// This is the test-harness carve-out described in PRD §11.4. It lives in
/// `tool/`, is never referenced from `lib/`, and never ships in the app bundle:
/// the product itself must contain no `SendInput` call (NG4).
Future<void> _injectSyntheticKeys(int count, Duration spacing) async {
  final input = calloc<INPUT>(2);
  try {
    for (var i = 0; i < count; i++) {
      // Async spacing rather than Sleep(): the drain timer must keep running,
      // and the burst has to span several hook re-arms to exercise the
      // duplicate-suppression path at all.
      await Future<void>.delayed(spacing);
      final vk = VIRTUAL_KEY(0x7C + (i % 12)); // VK_F13 .. VK_F24

      input[0].type = INPUT_KEYBOARD;
      input[0].ki.wVk = vk;
      input[0].ki.dwFlags = const KEYBD_EVENT_FLAGS(0);

      input[1].type = INPUT_KEYBOARD;
      input[1].ki.wVk = vk;
      input[1].ki.dwFlags = KEYEVENTF_KEYUP;

      SendInput(2, input, sizeOf<INPUT>());
    }
  } finally {
    calloc.free(input);
  }
}

Future<void> main(List<String> args) async {
  final inject = args.contains('--inject');
  final positional = args.where((a) => !a.startsWith('--')).toList();
  final seconds = positional.isEmpty ? 10 : int.parse(positional.first);

  final dll = _dllCandidates
      .map((p) => File(p))
      .firstWhere((f) => f.existsSync(), orElse: () {
    stderr.writeln('keysense_win32.dll not found — run: flutter build windows');
    exit(1);
  });

  final native = KeySenseNative.fromPath(dll.absolute.path);
  stdout.writeln('Loaded ${dll.path}');
  stdout.writeln('QPC frequency: ${native.qpcFrequency} Hz');

  final rc = native.start();
  if (rc != 0) {
    stderr.writeln('ks_start failed: $rc (negative values are Win32 errors)');
    exit(2);
  }
  stdout.writeln('Capture started. Type anywhere for ${seconds}s...\n');

  // Exercise the re-arm path far more often than production, so a smoke run
  // actually covers it rather than leaving it untested until a 5-minute soak.
  native.setRearmInterval(const Duration(seconds: 3));

  var keyDowns = 0;
  var keyUps = 0;
  var foreground = 0;
  var lifecycle = 0;
  var injected = 0;
  final vkCounts = <int, int>{};
  final apps = <int, String>{};

  final done = Completer<void>();
  final drain = Timer.periodic(const Duration(milliseconds: 100), (_) {
    for (final r in native.drain()) {
      switch (r.type) {
        case 0:
          if (r.flags & 0x04 != 0 || r.flags & 0x08 != 0) injected++;
          if (r.flags & 0x01 != 0) {
            keyUps++;
          } else {
            keyDowns++;
            vkCounts[r.a] = (vkCounts[r.a] ?? 0) + 1;
          }
        case 1:
          foreground++;
          apps.putIfAbsent(r.a, () => native.appPath(r.a) ?? '<unknown>');
        case 2:
          lifecycle++;
          stdout.writeln('  lifecycle event: reason=${r.a}');
        case 3:
          stdout.writeln('  hook state change: ${r.a}');
      }
    }
  });

  if (inject) {
    // Spread across the whole run so the burst crosses several re-arms.
    final spacing = Duration(milliseconds: (seconds * 1000 - 1500) ~/ 60);
    stdout.writeln('Injecting 60 synthetic F13-F24 presses over '
        '${(spacing.inMilliseconds * 60) / 1000}s (spans re-arms)...');
    unawaited(_injectSyntheticKeys(60, spacing));
  }

  Timer(Duration(seconds: seconds), () => done.complete());
  await done.future;
  drain.cancel();

  final s = native.stats();
  stdout.writeln('\n--- results ---');
  stdout.writeln('key downs (incl. auto-repeat): $keyDowns');
  stdout.writeln('key ups:                       $keyUps');
  stdout.writeln('distinct virtual keys:         ${vkCounts.length}');
  stdout.writeln('injected events seen:          $injected');
  stdout.writeln('foreground changes:            $foreground');
  stdout.writeln('lifecycle events:              $lifecycle');
  stdout.writeln('');
  stdout.writeln('native produced:  ${s.eventsProduced}');
  stdout.writeln('native dropped:   ${s.eventsDropped}');
  stdout.writeln('queue depth:      ${s.queueDepth}');
  stdout.writeln('hook generation:  ${s.generation}');
  stdout.writeln('hook re-arms:     ${s.rearmCount}');
  stdout.writeln('hook state:       ${_hookState(s.hookState)}');
  stdout.writeln('app slots:        ${s.appSlotCount}');
  stdout.writeln('lifecycle window: '
      '${s.lifecycleWindowOk ? "ok" : "FAILED (win32 error ${s.lifecycleLastError})"}');

  if (apps.isNotEmpty) {
    stdout.writeln('\napplications seen:');
    apps.forEach((slot, path) => stdout.writeln('  [$slot] $path'));
  }

  native.stop();
  stdout.writeln('\nStopped.');

  final captureOk = !inject || keyDowns >= 60;
  final ok = s.hookState == 1 &&
      s.eventsDropped == 0 &&
      s.rearmCount > 0 &&
      captureOk;

  if (inject && !captureOk) {
    stdout.writeln('\nFAIL — injected 60 presses but captured $keyDowns.');
  }
  // Exactly one record per injected press proves the re-arm overlap is not
  // producing duplicates: two hooks are briefly in the chain during each of
  // the re-arms above.
  if (inject && keyDowns > 60) {
    stdout.writeln('\nWARN — captured $keyDowns for 60 injected presses; '
        're-arm may be double-delivering.');
  }

  stdout.writeln(ok
      ? '\nPASS — hook healthy, no drops, re-arm exercised'
          '${inject ? ', $keyDowns/60 injected presses captured' : ''}.'
      : '\nCHECK — review the counters above.');
  exit(ok ? 0 : 3);
}

String _hookState(int s) =>
    switch (s) { 0 => 'stopped', 1 => 'healthy', 2 => 'error', _ => '?' };
