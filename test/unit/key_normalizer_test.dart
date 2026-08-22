import 'package:flutter_test/flutter_test.dart';
import 'package:keysense/capture/key_normalizer.dart';
import 'package:keysense/domain/key_category.dart';

void main() {
  const n = KeyNormalizer();

  String norm(int vk, {int scan = 0, bool ext = false}) =>
      n.normalize(virtualKey: vk, scanCode: scan, extended: ext);

  group('letters, digits, function keys', () {
    test('letters map to KeyX', () {
      expect(norm(0x41), 'KeyA');
      expect(norm(0x5A), 'KeyZ');
    });

    test('digits map to DigitN', () {
      expect(norm(0x30), 'Digit0');
      expect(norm(0x39), 'Digit9');
    });

    test('function keys span F1 to F24', () {
      expect(norm(0x70), 'F1');
      expect(norm(0x7B), 'F12');
      expect(norm(0x87), 'F24');
    });
  });

  group('modifier disambiguation', () {
    test('shift is distinguished by scan code', () {
      expect(norm(0x10, scan: 0x2A), 'ShiftLeft');
      expect(norm(0x10, scan: 0x36), 'ShiftRight');
    });

    test('control and alt are distinguished by the extended flag', () {
      expect(norm(0x11, ext: false), 'ControlLeft');
      expect(norm(0x11, ext: true), 'ControlRight');
      expect(norm(0x12, ext: false), 'AltLeft');
      expect(norm(0x12, ext: true), 'AltRight');
    });

    test('specific modifier VKs are honoured directly', () {
      expect(norm(0xA0), 'ShiftLeft');
      expect(norm(0xA1), 'ShiftRight');
      expect(norm(0xA3), 'ControlRight');
      expect(norm(0xA5), 'AltRight');
    });

    test('left and right never collapse — PRD FR-CAP-002', () {
      expect(norm(0x10, scan: 0x2A), isNot(norm(0x10, scan: 0x36)));
    });
  });

  group('numpad versus navigation', () {
    // With NumLock off the numpad reports navigation virtual keys. The real
    // navigation cluster sets the extended flag; the numpad does not.
    test('extended navigation keys are the navigation cluster', () {
      expect(norm(0x25, ext: true), 'ArrowLeft');
      expect(norm(0x24, ext: true), 'Home');
      expect(norm(0x2D, ext: true), 'Insert');
      expect(norm(0x2E, ext: true), 'Delete');
    });

    test('non-extended navigation keys are the numpad', () {
      expect(norm(0x25), 'Numpad4');
      expect(norm(0x24), 'Numpad7');
      expect(norm(0x2D), 'Numpad0');
      expect(norm(0x0C), 'Numpad5');
    });

    test('numpad decimal is not counted as Delete', () {
      // The regression that would silently inflate the correction ratio for
      // every user who types on the numpad with NumLock off.
      expect(norm(0x2E, ext: false), 'NumpadDecimal');
      expect(n.categorize(norm(0x2E, ext: false)), KeyCategory.character);
      expect(n.categorize(norm(0x2E, ext: true)), KeyCategory.correction);
    });

    test('numpad Enter is distinct from main Enter', () {
      expect(norm(0x0D, ext: false), 'Enter');
      expect(norm(0x0D, ext: true), 'NumpadEnter');
    });
  });

  group('categorisation — PRD §8.1', () {
    test('character-like set', () {
      for (final k in ['KeyA', 'Digit5', 'Space', 'Comma', 'Slash', 'Numpad3']) {
        expect(n.categorize(k), KeyCategory.character, reason: k);
        expect(n.categorize(k).isCharacterLike, isTrue);
      }
    });

    test('correction set is exactly Backspace and Delete', () {
      expect(n.categorize('Backspace'), KeyCategory.correction);
      expect(n.categorize('Delete'), KeyCategory.correction);
    });

    test('Enter and Tab are whitespace, not character-like', () {
      expect(n.categorize('Enter'), KeyCategory.whitespace);
      expect(n.categorize('Tab'), KeyCategory.whitespace);
      expect(n.categorize('Enter').isCharacterLike, isFalse);
    });

    test('modifiers, navigation, function and system are excluded', () {
      expect(n.categorize('ShiftLeft'), KeyCategory.modifier);
      expect(n.categorize('ArrowUp'), KeyCategory.navigation);
      expect(n.categorize('F5'), KeyCategory.function);
      expect(n.categorize('Escape'), KeyCategory.system);
      expect(n.categorize('AudioVolumeUp'), KeyCategory.system);
    });

    test('F-prefixed non-function keys are not misread as function keys', () {
      expect(n.categorize('F1'), KeyCategory.function);
      expect(n.categorize('F24'), KeyCategory.function);
      expect(n.categorize('F25'), KeyCategory.unknown);
    });
  });

  test('unmapped keys are counted, never dropped', () {
    final id = norm(0xFE);
    expect(id, 'Unknown_0xFE');
    expect(n.categorize(id), KeyCategory.unknown);
  });

  test('chord tokens collapse left and right variants', () {
    expect(KeyNormalizer.chordToken('ControlLeft'), 'Ctrl');
    expect(KeyNormalizer.chordToken('ControlRight'), 'Ctrl');
    expect(KeyNormalizer.chordToken('KeyA'), isNull);
  });
}
