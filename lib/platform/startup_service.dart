import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

/// Argument the startup entry passes so the app knows Windows launched it at
/// sign-in rather than the user launching it.
///
/// A background tracker started at login belongs in the tray, not in front of
/// whatever you were about to do. Carrying that in the command is more reliable
/// than a stored preference, which can disagree with how the app was actually
/// started.
const String kStartupFlag = '--startup';

/// Controls whether KeySense launches when the user signs in.
///
/// Kept behind an interface because the mechanism changes with packaging: a
/// plain Win32 build uses the per-user `Run` key, but an MSIX package
/// virtualises the registry — that write silently goes nowhere — and must use
/// the `windows.startupTask` manifest extension instead. Swapping the
/// implementation is the whole migration.
abstract interface class StartupService {
  Future<bool> isEnabled();
  Future<void> setEnabled(bool enabled);

  /// Rewrites the entry if it is enabled but points somewhere else.
  ///
  /// Reinstalling to a different folder leaves a stale command behind, which
  /// then fails silently at the next sign-in — the app simply never starts and
  /// nothing says why.
  Future<void> reconcile();
}

/// Per-user `Run` key. Requires no administrator privilege (PRD SEC-006).
class RegistryStartupService implements StartupService {
  const RegistryStartupService();

  static const _valueName = 'KeySense';
  static const _subKey =
      r'Software\Microsoft\Windows\CurrentVersion\Run';

  /// Quoted so a path containing spaces is parsed as a single argument.
  static String get _command =>
      '"${Platform.resolvedExecutable}" $kStartupFlag';

  @override
  Future<bool> isEnabled() async => (await registeredCommand()) != null;

  /// The currently registered command, or null when there is no entry.
  Future<String?> registeredCommand() async {
    if (!Platform.isWindows) return null;

    final sub = _subKey.toNativeUtf16();
    final name = _valueName.toNativeUtf16();
    final key = calloc<Pointer>();
    try {
      if (RegOpenKeyEx(HKEY_CURRENT_USER, PCWSTR(sub), 0, KEY_READ, key) !=
          ERROR_SUCCESS) {
        return null;
      }
      final hKey = HKEY(key.value);
      try {
        // Size first — the command length is not known up front.
        final size = calloc<Uint32>();
        try {
          if (RegQueryValueEx(hKey, PCWSTR(name), nullptr, nullptr, size) !=
                  ERROR_SUCCESS ||
              size.value == 0) {
            return null;
          }
          // Two extra bytes so the result is terminated even if the stored
          // value was written without a terminator.
          final buffer = calloc<Uint8>(size.value + 2);
          try {
            if (RegQueryValueEx(hKey, PCWSTR(name), nullptr, buffer, size) !=
                ERROR_SUCCESS) {
              return null;
            }
            return buffer.cast<Utf16>().toDartString();
          } finally {
            calloc.free(buffer);
          }
        } finally {
          calloc.free(size);
        }
      } finally {
        RegCloseKey(hKey);
      }
    } finally {
      calloc.free(sub);
      calloc.free(name);
      calloc.free(key);
    }
  }

  @override
  Future<void> setEnabled(bool enabled) async {
    if (!Platform.isWindows) return;

    final sub = _subKey.toNativeUtf16();
    final name = _valueName.toNativeUtf16();
    final key = calloc<Pointer>();
    try {
      if (RegOpenKeyEx(HKEY_CURRENT_USER, PCWSTR(sub), 0, KEY_WRITE, key) !=
          ERROR_SUCCESS) {
        return;
      }
      final hKey = HKEY(key.value);
      try {
        if (enabled) {
          final command = _command;
          final value = command.toNativeUtf16();
          try {
            RegSetValueEx(
              hKey,
              PCWSTR(name),
              REG_SZ,
              value.cast<Uint8>(),
              (command.length + 1) * 2,
            );
          } finally {
            calloc.free(value);
          }
        } else {
          RegDeleteValue(hKey, PCWSTR(name));
        }
      } finally {
        RegCloseKey(hKey);
      }
    } finally {
      calloc.free(sub);
      calloc.free(name);
      calloc.free(key);
    }
  }

  @override
  Future<void> reconcile() async {
    if (!Platform.isWindows) return;

    final current = await registeredCommand();
    if (current == null) return; // not enabled; nothing to reconcile

    if (current != _command) {
      // Points at an old install location, or predates the startup flag.
      // Rewriting is safe — the user already asked for launch-at-sign-in.
      await setEnabled(true);
    }
  }
}

/// Used in tests and on non-Windows hosts.
class FakeStartupService implements StartupService {
  bool _enabled = false;

  @override
  Future<bool> isEnabled() async => _enabled;

  @override
  Future<void> setEnabled(bool enabled) async => _enabled = enabled;

  @override
  Future<void> reconcile() async {}
}
