import 'package:flutter_test/flutter_test.dart';
import 'package:keysense/capture/active_time_accumulator.dart';
import 'package:keysense/domain/metrics.dart';

void main() {
  group('active typing time — PRD §8.4', () {
    late ActiveTimeAccumulator a;
    setUp(() => a = ActiveTimeAccumulator());

    test('a single isolated press contributes exactly the burst tail', () {
      a.record(0);
      expect(a.activeMs, 1000);
      expect(a.burstCount, 1);
    });

    test('presses within the ceiling accumulate their gaps', () {
      a.record(0);
      a.record(200);
      a.record(400);
      // 1000 tail + 200 + 200
      expect(a.activeMs, 1400);
      expect(a.burstCount, 1);
    });

    test('a gap beyond the ceiling starts a new burst and adds no idle time',
        () {
      a.record(0);
      a.record(200);
      a.record(60000); // 60s idle
      // burst 1: 1000 + 200, burst 2: 1000
      expect(a.activeMs, 2200);
      expect(a.burstCount, 2);
      expect(a.activeMs, lessThan(60000),
          reason: 'idle time must never be counted as active');
    });

    test('a gap exactly at the ceiling still counts as one burst', () {
      a.record(0);
      a.record(5000);
      expect(a.burstCount, 1);
      expect(a.activeMs, 6000);
    });

    test('one gap beyond the ceiling splits the burst', () {
      a.record(0);
      a.record(5001);
      expect(a.burstCount, 2);
      expect(a.activeMs, 2000);
    });

    test('steady typing approximates real elapsed time', () {
      for (var ts = 0; ts <= 60000; ts += 150) {
        a.record(ts);
      }
      expect(a.activeMs, 61000); // 1000 tail + 60000 of gaps
    });

    test('breakBurst forces the next press to open a new burst', () {
      a.record(0);
      a.breakBurst();
      a.record(100);
      expect(a.burstCount, 2);
      expect(a.activeMs, 2000);
    });

    test('non-monotonic input cannot subtract time', () {
      a.record(1000);
      a.record(900); // must not go backwards
      expect(a.activeMs, greaterThanOrEqualTo(1000));
    });
  });

  group('estimated words and WPM — PRD §8.3, §8.5', () {
    test('five characters make one word', () {
      expect(Metrics.estimatedWords(0), 0);
      expect(Metrics.estimatedWords(5), 1);
      expect(Metrics.estimatedWords(1000), 200);
    });

    test('WPM is suppressed below 30 seconds of activity', () {
      expect(
        Metrics.estimatedWpm(characterLikePresses: 100, activeTypingMs: 29999),
        isNull,
      );
      expect(
        Metrics.estimatedWpm(characterLikePresses: 100, activeTypingMs: 30000),
        isNotNull,
      );
    });

    test('the suppression rule prevents nonsense spikes', () {
      // 3 keys in 400ms would extrapolate to 90 WPM from nothing at all.
      expect(
        Metrics.estimatedWpm(characterLikePresses: 3, activeTypingMs: 400),
        isNull,
      );
    });

    test('WPM matches the definition', () {
      // 1500 chars = 300 words over 5 minutes = 60 WPM
      final wpm = Metrics.estimatedWpm(
        characterLikePresses: 1500,
        activeTypingMs: 300000,
      );
      expect(wpm, closeTo(60, 0.001));
    });
  });

  group('correction ratio — PRD §8.6', () {
    test('matches the worked example in the PRD', () {
      final r = Metrics.correctionRatio(
        correctionPresses: 400,
        characterLikePresses: 10000,
      );
      expect(r, closeTo(0.04, 1e-9));
    });

    test('zero characters does not divide by zero', () {
      expect(
        Metrics.correctionRatio(
            correctionPresses: 5, characterLikePresses: 0),
        5.0,
      );
    });

    test('may exceed 100% when more is deleted than typed', () {
      final r = Metrics.correctionRatio(
        correctionPresses: 150,
        characterLikePresses: 100,
      );
      expect(r, greaterThan(1.0),
          reason: 'documented and intentional, not a bug');
    });
  });
}
