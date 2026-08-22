import '../domain/key_category.dart';

/// Translates raw Windows keyboard data into a stable, layout-independent key
/// identity (TDD §5.1).
///
/// Identities follow the W3C `KeyboardEvent.code` vocabulary — `KeyA`,
/// `ShiftLeft`, `NumpadEnter` — which names the **physical position** of a key
/// rather than the character it produces. That choice is what makes the heatmap
/// meaningful and makes non-US layouts a data change rather than a rewrite.
///
/// This class is pure Dart with no Windows dependency: it takes three integers
/// and returns a string, which is what allows the whole capture pipeline to be
/// unit-tested on any platform.
class KeyNormalizer {
  const KeyNormalizer();

  /// Left/right Shift are distinguished by scan code rather than by the
  /// extended flag, which Shift does not set.
  static const int _scanShiftLeft = 0x2A;
  static const int _scanShiftRight = 0x36;

  /// Resolves `(virtualKey, scanCode, extended)` to a stable key identity.
  ///
  /// [extended] is the `LLKHF_EXTENDED` flag from `KBDLLHOOKSTRUCT`.
  String normalize({
    required int virtualKey,
    required int scanCode,
    required bool extended,
  }) {
    // Letters and digits: contiguous ranges, no ambiguity.
    if (virtualKey >= 0x41 && virtualKey <= 0x5A) {
      return 'Key${String.fromCharCode(virtualKey)}';
    }
    if (virtualKey >= 0x30 && virtualKey <= 0x39) {
      return 'Digit${virtualKey - 0x30}';
    }
    if (virtualKey >= 0x60 && virtualKey <= 0x69) {
      return 'Numpad${virtualKey - 0x60}';
    }
    if (virtualKey >= 0x70 && virtualKey <= 0x87) {
      return 'F${virtualKey - 0x6F}';
    }

    switch (virtualKey) {
      // ----- Ambiguous modifiers -------------------------------------------
      // The hook reports the generic VK unless the key is pressed alone, so
      // both the generic and specific forms must be handled.
      case 0x10: // VK_SHIFT
        if (scanCode == _scanShiftRight) return 'ShiftRight';
        if (scanCode == _scanShiftLeft) return 'ShiftLeft';
        return 'ShiftLeft'; // conservative default; scan code is reliable here
      case 0xA0:
        return 'ShiftLeft';
      case 0xA1:
        return 'ShiftRight';

      case 0x11: // VK_CONTROL
        return extended ? 'ControlRight' : 'ControlLeft';
      case 0xA2:
        return 'ControlLeft';
      case 0xA3:
        return 'ControlRight';

      case 0x12: // VK_MENU (Alt)
        return extended ? 'AltRight' : 'AltLeft';
      case 0xA4:
        return 'AltLeft';
      case 0xA5:
        return 'AltRight';

      case 0x5B:
        return 'MetaLeft';
      case 0x5C:
        return 'MetaRight';

      // ----- Numpad-vs-navigation ------------------------------------------
      // With NumLock off, the numeric keypad reports navigation virtual keys.
      // The real navigation cluster sets the extended flag; the numpad does
      // not. Without this distinction a numpad press would be miscounted as an
      // arrow key — and NumpadDecimal would be counted as Delete, corrupting
      // the correction ratio.
      case 0x2D: // VK_INSERT
        return extended ? 'Insert' : 'Numpad0';
      case 0x23: // VK_END
        return extended ? 'End' : 'Numpad1';
      case 0x28: // VK_DOWN
        return extended ? 'ArrowDown' : 'Numpad2';
      case 0x22: // VK_NEXT
        return extended ? 'PageDown' : 'Numpad3';
      case 0x25: // VK_LEFT
        return extended ? 'ArrowLeft' : 'Numpad4';
      case 0x0C: // VK_CLEAR — numpad 5 with NumLock off
        return 'Numpad5';
      case 0x27: // VK_RIGHT
        return extended ? 'ArrowRight' : 'Numpad6';
      case 0x24: // VK_HOME
        return extended ? 'Home' : 'Numpad7';
      case 0x26: // VK_UP
        return extended ? 'ArrowUp' : 'Numpad8';
      case 0x21: // VK_PRIOR
        return extended ? 'PageUp' : 'Numpad9';
      case 0x2E: // VK_DELETE
        return extended ? 'Delete' : 'NumpadDecimal';

      // ----- Numpad operators ----------------------------------------------
      case 0x6A:
        return 'NumpadMultiply';
      case 0x6B:
        return 'NumpadAdd';
      case 0x6C:
        return 'NumpadComma';
      case 0x6D:
        return 'NumpadSubtract';
      case 0x6E:
        return 'NumpadDecimal';
      case 0x6F:
        return 'NumpadDivide';

      // ----- Main block -----------------------------------------------------
      case 0x08:
        return 'Backspace';
      case 0x09:
        return 'Tab';
      case 0x0D: // VK_RETURN
        return extended ? 'NumpadEnter' : 'Enter';
      case 0x13:
        return 'Pause';
      case 0x14:
        return 'CapsLock';
      case 0x1B:
        return 'Escape';
      case 0x20:
        return 'Space';
      case 0x2C:
        return 'PrintScreen';
      case 0x5D:
        return 'ContextMenu';
      case 0x90:
        return 'NumLock';
      case 0x91:
        return 'ScrollLock';

      // ----- OEM keys (US layout positions) --------------------------------
      case 0xBA:
        return 'Semicolon';
      case 0xBB:
        return 'Equal';
      case 0xBC:
        return 'Comma';
      case 0xBD:
        return 'Minus';
      case 0xBE:
        return 'Period';
      case 0xBF:
        return 'Slash';
      case 0xC0:
        return 'Backquote';
      case 0xDB:
        return 'BracketLeft';
      case 0xDC:
        return 'Backslash';
      case 0xDD:
        return 'BracketRight';
      case 0xDE:
        return 'Quote';
      case 0xE2:
        return 'IntlBackslash';

      // ----- Media and browser ---------------------------------------------
      case 0xA6:
        return 'BrowserBack';
      case 0xA7:
        return 'BrowserForward';
      case 0xA8:
        return 'BrowserRefresh';
      case 0xA9:
        return 'BrowserStop';
      case 0xAA:
        return 'BrowserSearch';
      case 0xAB:
        return 'BrowserFavorites';
      case 0xAC:
        return 'BrowserHome';
      case 0xAD:
        return 'AudioVolumeMute';
      case 0xAE:
        return 'AudioVolumeDown';
      case 0xAF:
        return 'AudioVolumeUp';
      case 0xB0:
        return 'MediaTrackNext';
      case 0xB1:
        return 'MediaTrackPrevious';
      case 0xB2:
        return 'MediaStop';
      case 0xB3:
        return 'MediaPlayPause';
      case 0xB4:
        return 'LaunchMail';
      case 0xB5:
        return 'LaunchMediaPlayer';
      case 0xB6:
        return 'LaunchApp1';
      case 0xB7:
        return 'LaunchApp2';

      default:
        // Counted, never dropped: an unmapped key on an unusual keyboard
        // should show up as a visible gap in the data, not vanish silently.
        return 'Unknown_0x${virtualKey.toRadixString(16).toUpperCase().padLeft(2, '0')}';
    }
  }

  /// Classifies a normalized key identity per PRD §8.1.
  KeyCategory categorize(String keyId) {
    if (keyId.startsWith('Key') || keyId.startsWith('Digit')) {
      return KeyCategory.character;
    }
    if (keyId.startsWith('F') && _isFunctionKey(keyId)) {
      return KeyCategory.function;
    }
    if (keyId.startsWith('Numpad')) {
      // Numpad digits and operators produce characters; NumpadEnter does not.
      return keyId == 'NumpadEnter'
          ? KeyCategory.whitespace
          : KeyCategory.character;
    }
    if (keyId.startsWith('Browser') ||
        keyId.startsWith('Audio') ||
        keyId.startsWith('Media') ||
        keyId.startsWith('Launch')) {
      return KeyCategory.system;
    }
    if (keyId.startsWith('Unknown_')) return KeyCategory.unknown;

    return switch (keyId) {
      'Space' ||
      'Semicolon' ||
      'Equal' ||
      'Comma' ||
      'Minus' ||
      'Period' ||
      'Slash' ||
      'Backquote' ||
      'BracketLeft' ||
      'Backslash' ||
      'BracketRight' ||
      'Quote' ||
      'IntlBackslash' =>
        KeyCategory.character,
      'Backspace' || 'Delete' => KeyCategory.correction,
      'Enter' || 'Tab' => KeyCategory.whitespace,
      'ShiftLeft' ||
      'ShiftRight' ||
      'ControlLeft' ||
      'ControlRight' ||
      'AltLeft' ||
      'AltRight' ||
      'MetaLeft' ||
      'MetaRight' ||
      'CapsLock' =>
        KeyCategory.modifier,
      'ArrowUp' ||
      'ArrowDown' ||
      'ArrowLeft' ||
      'ArrowRight' ||
      'Home' ||
      'End' ||
      'PageUp' ||
      'PageDown' ||
      'Insert' =>
        KeyCategory.navigation,
      'Escape' ||
      'PrintScreen' ||
      'Pause' ||
      'NumLock' ||
      'ScrollLock' ||
      'ContextMenu' =>
        KeyCategory.system,
      _ => KeyCategory.unknown,
    };
  }

  /// Canonical modifier token used when composing chord identities, or null if
  /// [keyId] is not a chord-forming modifier.
  ///
  /// Left and right variants collapse here — `Ctrl+C` is one shortcut however
  /// it was pressed — even though they remain distinct in per-key statistics.
  static String? chordToken(String keyId) => switch (keyId) {
        'ControlLeft' || 'ControlRight' => 'Ctrl',
        'ShiftLeft' || 'ShiftRight' => 'Shift',
        'AltLeft' || 'AltRight' => 'Alt',
        'MetaLeft' || 'MetaRight' => 'Meta',
        _ => null,
      };

  static bool _isFunctionKey(String keyId) {
    if (keyId.length < 2 || keyId.length > 3) return false;
    final n = int.tryParse(keyId.substring(1));
    return n != null && n >= 1 && n <= 24;
  }
}
