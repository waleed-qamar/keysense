import 'package:flutter_test/flutter_test.dart';
import 'package:keysense/capture/key_normalizer.dart';
import 'package:keysense/capture/repeat_collapser.dart';
import 'package:keysense/domain/key_category.dart';

void main() {
  late RepeatCollapser c;

  setUp(() => c = RepeatCollapser());

  KeyPress? down(String key, int ts,
          {KeyCategory cat = KeyCategory.character}) =>
      c.onKeyDown(
        keyId: key,
        category: cat,
        timestampMs: ts,
        chordToken: KeyNormalizer.chordToken(key),
      );

  KeyRelease? up(String key, int ts) => c.onKeyUp(
        keyId: key,
        timestampMs: ts,
        chordToken: KeyNormalizer.chordToken(key),
      );

  group('auto-repeat collapsing — PRD §9.2', () {
    test('a single press emits once', () {
      expect(down('KeyA', 0), isNotNull);
      expect(up('KeyA', 80)?.holdMs, 80);
    });

    test('held key emits exactly one press regardless of repeat count', () {
      expect(down('Backspace', 0, cat: KeyCategory.correction), isNotNull);

      // Windows delivers auto-repeat as bare key-downs, ~30/sec.
      var repeats = 0;
      for (var ts = 500; ts <= 2000; ts += 33) {
        if (down('Backspace', ts, cat: KeyCategory.correction) == null) {
          repeats++;
        }
      }

      expect(repeats, greaterThan(40),
          reason: 'the scenario must actually generate repeats');

      final release = up('Backspace', 2100);
      expect(release!.repeatCount, repeats);
      expect(release.holdMs, 2100);
    });

    test('repeat data is retained rather than discarded', () {
      down('KeyX', 0);
      down('KeyX', 100);
      down('KeyX', 200);
      final r = up('KeyX', 300)!;
      expect(r.repeatCount, 2);
      expect(r.holdMs, 300);
    });

    test('re-press after release emits a new press', () {
      expect(down('KeyA', 0), isNotNull);
      up('KeyA', 50);
      expect(down('KeyA', 100), isNotNull);
    });
  });

  group('missed key-up recovery', () {
    test('stale held keys expire after the timeout', () {
      down('KeyA', 0);
      expect(c.isDown('KeyA'), isTrue);

      c.expireStale(29000);
      expect(c.isDown('KeyA'), isTrue, reason: 'not yet stale');

      c.expireStale(31000);
      expect(c.isDown('KeyA'), isFalse);
      expect(down('KeyA', 32000), isNotNull, reason: 'press works again');
    });

    test('expiry is measured from the last repeat, not the initial press', () {
      down('KeyA', 0);
      down('KeyA', 25000); // repeat keeps it alive
      c.expireStale(31000);
      expect(c.isDown('KeyA'), isTrue);
      c.expireStale(56000);
      expect(c.isDown('KeyA'), isFalse);
    });

    test('key-up with no matching down returns null', () {
      expect(up('KeyA', 100), isNull);
    });
  });

  group('modifier tracking for chords', () {
    test('held modifiers appear on subsequent presses', () {
      down('ControlLeft', 0, cat: KeyCategory.modifier);
      final press = down('KeyC', 50)!;
      expect(press.heldModifiers, {'Ctrl'});
    });

    test('a modifier does not modify itself', () {
      down('ControlLeft', 0, cat: KeyCategory.modifier);
      final shift = down('ShiftLeft', 10, cat: KeyCategory.modifier)!;
      expect(shift.heldModifiers, isEmpty);
    });

    test('multiple modifiers accumulate', () {
      down('ControlLeft', 0, cat: KeyCategory.modifier);
      down('ShiftLeft', 10, cat: KeyCategory.modifier);
      expect(down('KeyS', 20)!.heldModifiers, {'Ctrl', 'Shift'});
    });

    test('releasing a modifier clears it', () {
      down('ControlLeft', 0, cat: KeyCategory.modifier);
      up('ControlLeft', 30);
      expect(down('KeyC', 40)!.heldModifiers, isEmpty);
    });

    test('holding both Ctrl keys keeps the token until both release', () {
      down('ControlLeft', 0, cat: KeyCategory.modifier);
      down('ControlRight', 5, cat: KeyCategory.modifier);
      up('ControlLeft', 10);
      expect(down('KeyC', 15)!.heldModifiers, {'Ctrl'});
      up('ControlRight', 20);
      expect(down('KeyV', 25)!.heldModifiers, isEmpty);
    });
  });

  test('reset clears everything at a discontinuity', () {
    down('ControlLeft', 0, cat: KeyCategory.modifier);
    down('KeyA', 10);
    c.reset();
    expect(c.isDown('KeyA'), isFalse);
    expect(c.heldModifierTokens, isEmpty);
    expect(down('KeyA', 20), isNotNull);
  });
}
