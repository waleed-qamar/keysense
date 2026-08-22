import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// Local-only diagnostic log.
///
/// Exists because a crash on someone else's machine is otherwise invisible: the
/// process disappears and there is nothing to read. Milestones are written as
/// the app starts so that even a hard crash — an access violation, which Dart
/// cannot catch — leaves a trail ending at the last thing that worked.
///
/// Never written here: key identities, key counts, application paths, or
/// anything derived from typed input (PRD §16). The file is safe to paste in a
/// bug report, which is the point.
class AppLog {
  AppLog._();

  static File? _file;
  static bool _failed = false;

  static const int _maxBytes = 256 * 1024;

  /// Points the log at the app data directory. Before this is called, writes
  /// are silently dropped rather than risking an exception during startup.
  static Future<void> initialize(Directory dataDir) async {
    try {
      final file = File('${dataDir.path}${Platform.pathSeparator}keysense.log');

      // Keep one previous run for comparison; a crash log is most useful next
      // to the run that preceded it.
      if (await file.exists() && await file.length() > _maxBytes) {
        final previous =
            File('${dataDir.path}${Platform.pathSeparator}keysense.log.1');
        if (await previous.exists()) await previous.delete();
        await file.rename(previous.path);
      }
      _file = File(file.path);
      await _file!.parent.create(recursive: true);
      // The executable's timestamp identifies the build precisely. Without it
      // there is no way to tell from a log whether a reported problem came
      // from the binary that was supposed to fix it.
      String build;
      try {
        final exe = File(Platform.resolvedExecutable);
        build = exe.lastModifiedSync().toIso8601String();
      } catch (_) {
        build = 'unknown';
      }

      write('--- session start ${DateTime.now().toIso8601String()} '
          '| ${Platform.operatingSystemVersion} '
          '| dart ${Platform.version.split(' ').first} '
          '| build $build ---');
    } catch (_) {
      _failed = true;
    }
  }

  /// Records a startup milestone. Deliberately synchronous: an async write can
  /// still be queued when the process dies, and a milestone that never reaches
  /// disk is worthless.
  static void write(String message) {
    if (_failed) return;
    final line = '${DateTime.now().toIso8601String()}  $message\n';
    // Never write to stdout in a release build. A packaged Windows GUI app
    // has no console attached, so the handle is invalid and the write
    // throws — which is how a logger meant to explain crashes causes one.
    if (!kReleaseMode) {
      try {
        stdout.write(line);
      } catch (_) {
        // No console attached. The file is the real log.
      }
    }
    final file = _file;
    if (file == null) return;
    try {
      file.writeAsStringSync(line, mode: FileMode.append, flush: true);
    } catch (_) {
      _failed = true;
    }
  }

  static void error(String context, Object error, [StackTrace? stack]) {
    write('ERROR in $context: $error');
    if (stack != null) {
      // Trim: the first frames identify the fault, the rest is framework noise.
      final frames = stack.toString().split('\n').take(12).join('\n    ');
      write('    $frames');
    }
  }

  /// Runs [body], logging and swallowing any failure.
  ///
  /// Used for startup steps that are individually non-essential — the tray, the
  /// autostart entry. One of them failing must degrade the app, not prevent it
  /// from starting, which is what a bare `await` in the startup chain did.
  static Future<void> guard(String context, Future<void> Function() body) async {
    try {
      await body();
      write('ok: $context');
    } catch (e, st) {
      error(context, e, st);
    }
  }
}
