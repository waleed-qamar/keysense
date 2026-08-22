/// Physical keyboard geometry, expressed as data rather than a widget tree.
///
/// This is what makes PRD §13's international-layout obligation cheap: a new
/// layout is a new [KeyboardLayout] value, not a rewrite. It is also the single
/// source the heatmap and its accessible table view both render from, so the
/// two cannot disagree.
class KeyCap {
  const KeyCap(this.keyId, this.label, {this.units = 1});

  /// Normalized key identity, or null for a geometric spacer.
  final String? keyId;
  final String label;

  /// Width in key units; 1 unit is one standard key.
  final double units;

  bool get isSpacer => keyId == null;
}

class KeyRow {
  const KeyRow(this.keys);
  final List<KeyCap> keys;
}

class KeyBlock {
  const KeyBlock(this.rows);
  final List<KeyRow> rows;
}

class KeyboardLayout {
  const KeyboardLayout({
    required this.name,
    required this.main,
    required this.navigation,
    required this.numpad,
  });

  final String name;
  final KeyBlock main;
  final KeyBlock navigation;
  final KeyBlock numpad;

  /// Every real key on this layout, in visual order.
  Iterable<KeyCap> get allKeys sync* {
    for (final block in [main, navigation, numpad]) {
      for (final row in block.rows) {
        for (final k in row.keys) {
          if (!k.isSpacer) yield k;
        }
      }
    }
  }

  static const KeyCap _gap = KeyCap(null, '');

  /// Standard ANSI 104-key layout.
  static const ansi104 = KeyboardLayout(
    name: 'ANSI 104',
    main: KeyBlock([
      KeyRow([
        KeyCap('Escape', 'Esc'),
        KeyCap('F1', 'F1'), KeyCap('F2', 'F2'), KeyCap('F3', 'F3'),
        KeyCap('F4', 'F4'), KeyCap('F5', 'F5'), KeyCap('F6', 'F6'),
        KeyCap('F7', 'F7'), KeyCap('F8', 'F8'), KeyCap('F9', 'F9'),
        KeyCap('F10', 'F10'), KeyCap('F11', 'F11'), KeyCap('F12', 'F12'),
        KeyCap('PrintScreen', 'PrtSc'), KeyCap('ScrollLock', 'ScrLk'),
        KeyCap('Pause', 'Pause'),
      ]),
      KeyRow([
        KeyCap('Backquote', '`'),
        KeyCap('Digit1', '1'), KeyCap('Digit2', '2'), KeyCap('Digit3', '3'),
        KeyCap('Digit4', '4'), KeyCap('Digit5', '5'), KeyCap('Digit6', '6'),
        KeyCap('Digit7', '7'), KeyCap('Digit8', '8'), KeyCap('Digit9', '9'),
        KeyCap('Digit0', '0'),
        KeyCap('Minus', '-'), KeyCap('Equal', '='),
        KeyCap('Backspace', 'Backspace', units: 2),
      ]),
      KeyRow([
        KeyCap('Tab', 'Tab', units: 1.5),
        KeyCap('KeyQ', 'Q'), KeyCap('KeyW', 'W'), KeyCap('KeyE', 'E'),
        KeyCap('KeyR', 'R'), KeyCap('KeyT', 'T'), KeyCap('KeyY', 'Y'),
        KeyCap('KeyU', 'U'), KeyCap('KeyI', 'I'), KeyCap('KeyO', 'O'),
        KeyCap('KeyP', 'P'),
        KeyCap('BracketLeft', '['), KeyCap('BracketRight', ']'),
        KeyCap('Backslash', r'\', units: 1.5),
      ]),
      KeyRow([
        KeyCap('CapsLock', 'Caps', units: 1.8),
        KeyCap('KeyA', 'A'), KeyCap('KeyS', 'S'), KeyCap('KeyD', 'D'),
        KeyCap('KeyF', 'F'), KeyCap('KeyG', 'G'), KeyCap('KeyH', 'H'),
        KeyCap('KeyJ', 'J'), KeyCap('KeyK', 'K'), KeyCap('KeyL', 'L'),
        KeyCap('Semicolon', ';'), KeyCap('Quote', "'"),
        KeyCap('Enter', 'Enter', units: 2.2),
      ]),
      KeyRow([
        KeyCap('ShiftLeft', 'Shift', units: 2.4),
        KeyCap('KeyZ', 'Z'), KeyCap('KeyX', 'X'), KeyCap('KeyC', 'C'),
        KeyCap('KeyV', 'V'), KeyCap('KeyB', 'B'), KeyCap('KeyN', 'N'),
        KeyCap('KeyM', 'M'),
        KeyCap('Comma', ','), KeyCap('Period', '.'), KeyCap('Slash', '/'),
        KeyCap('ShiftRight', 'Shift', units: 2.6),
      ]),
      KeyRow([
        KeyCap('ControlLeft', 'Ctrl', units: 1.3),
        KeyCap('MetaLeft', 'Win', units: 1.3),
        KeyCap('AltLeft', 'Alt', units: 1.3),
        KeyCap('Space', 'Space', units: 6.4),
        KeyCap('AltRight', 'Alt', units: 1.3),
        KeyCap('MetaRight', 'Win', units: 1.3),
        KeyCap('ContextMenu', 'Menu', units: 1.3),
        KeyCap('ControlRight', 'Ctrl', units: 1.3),
      ]),
    ]),
    navigation: KeyBlock([
      KeyRow([_gap, _gap, _gap]),
      KeyRow([
        KeyCap('Insert', 'Ins'),
        KeyCap('Home', 'Home'),
        KeyCap('PageUp', 'PgUp'),
      ]),
      KeyRow([
        KeyCap('Delete', 'Del'),
        KeyCap('End', 'End'),
        KeyCap('PageDown', 'PgDn'),
      ]),
      KeyRow([_gap, KeyCap('ArrowUp', '↑'), _gap]),
      KeyRow([
        KeyCap('ArrowLeft', '←'),
        KeyCap('ArrowDown', '↓'),
        KeyCap('ArrowRight', '→'),
      ]),
    ]),
    numpad: KeyBlock([
      KeyRow([_gap, _gap, _gap, _gap]),
      KeyRow([
        KeyCap('NumLock', 'Num'),
        KeyCap('NumpadDivide', '/'),
        KeyCap('NumpadMultiply', '*'),
        KeyCap('NumpadSubtract', '−'),
      ]),
      KeyRow([
        KeyCap('Numpad7', '7'), KeyCap('Numpad8', '8'), KeyCap('Numpad9', '9'),
        KeyCap('NumpadAdd', '+'),
      ]),
      KeyRow([
        KeyCap('Numpad4', '4'), KeyCap('Numpad5', '5'), KeyCap('Numpad6', '6'),
        _gap,
      ]),
      KeyRow([
        KeyCap('Numpad1', '1'), KeyCap('Numpad2', '2'), KeyCap('Numpad3', '3'),
        KeyCap('NumpadEnter', 'Ent'),
      ]),
      KeyRow([
        KeyCap('Numpad0', '0', units: 2.1),
        KeyCap('NumpadDecimal', '.'),
      ]),
    ]),
  );
}

/// Human-readable names for the accessible table view, where a bare `↑` or `/`
/// would be ambiguous read aloud.
String keyDisplayName(String keyId) {
  if (keyId.startsWith('Key')) return keyId.substring(3);
  if (keyId.startsWith('Digit')) return keyId.substring(5);
  if (keyId.startsWith('Numpad')) {
    final rest = keyId.substring(6);
    return 'Numpad ${rest.isEmpty ? '' : rest}'.trim();
  }
  return switch (keyId) {
    'Backquote' => 'Backtick',
    'Minus' => 'Minus',
    'Equal' => 'Equals',
    'BracketLeft' => 'Left bracket',
    'BracketRight' => 'Right bracket',
    'Backslash' => 'Backslash',
    'Semicolon' => 'Semicolon',
    'Quote' => 'Apostrophe',
    'Comma' => 'Comma',
    'Period' => 'Period',
    'Slash' => 'Slash',
    'ArrowUp' => 'Up arrow',
    'ArrowDown' => 'Down arrow',
    'ArrowLeft' => 'Left arrow',
    'ArrowRight' => 'Right arrow',
    'ShiftLeft' => 'Left Shift',
    'ShiftRight' => 'Right Shift',
    'ControlLeft' => 'Left Ctrl',
    'ControlRight' => 'Right Ctrl',
    'AltLeft' => 'Left Alt',
    'AltRight' => 'Right Alt',
    'MetaLeft' => 'Left Windows',
    'MetaRight' => 'Right Windows',
    'CapsLock' => 'Caps Lock',
    'NumLock' => 'Num Lock',
    'ScrollLock' => 'Scroll Lock',
    'PrintScreen' => 'Print Screen',
    'ContextMenu' => 'Menu',
    'PageUp' => 'Page Up',
    'PageDown' => 'Page Down',
    _ => keyId,
  };
}
