import 'package:flutter_test/flutter_test.dart';
import 'package:keysense/capture/aggregation_buffer.dart';
import 'package:keysense/capture/capture_pipeline.dart';
import 'package:keysense/capture/raw_record.dart';
import 'package:keysense/capture/sessionizer.dart';
import 'package:keysense/core/clock.dart';
import 'package:keysense/domain/tracking.dart';

// Virtual-key codes used by the fixtures.
const vkA = 0x41;
const vkB = 0x42;
const vkSpace = 0x20;
const vkBackspace = 0x08;
const vkCtrl = 0x11;
const vkShift = 0x10;
const vkLeftArrow = 0x25;

class Harness {
  Harness({int idleTimeoutMs = 120000, Set<int> excludedSlots = const {}}) {
    buffer = AggregationBuffer();
    sessionizer = Sessionizer(
      buffer: buffer,
      idleTimeoutMs: idleTimeoutMs,
      onSessionClosed: closed.add,
    );
    pipeline = CapturePipeline(
      buffer: buffer,
      sessionizer: sessionizer,
      wallClock: FakeClock(),
      wallClockOffsetMs: 0,
      isApplicationExcluded: excludedSlots.contains,
    );
  }

  late final AggregationBuffer buffer;
  late final Sessionizer sessionizer;
  late final CapturePipeline pipeline;
  final List<ClosedSession> closed = [];

  /// A complete press: down then up.
  void type(int vk, int ts,
      {int scan = 0, bool ext = false, int gen = 1, int holdMs = 60}) {
    pipeline.process([
      RawRecord.keyDown(
          virtualKey: vk,
          timestampMs: ts,
          scanCode: scan,
          extended: ext,
          generation: gen),
      RawRecord.keyUp(
          virtualKey: vk,
          timestampMs: ts + holdMs,
          scanCode: scan,
          extended: ext,
          generation: gen),
    ]);
  }
}

void main() {
  group('session creation and closure', () {
    test('a press with no active session opens one', () {
      final h = Harness();
      expect(h.sessionizer.hasActiveSession, isFalse);
      h.type(vkA, 1000);
      expect(h.sessionizer.hasActiveSession, isTrue);
      expect(h.sessionizer.sessionStartedAtMs, 1000);
    });

    test('idle timeout closes the session', () {
      final h = Harness(idleTimeoutMs: 120000);
      h.type(vkA, 0);
      h.pipeline.tick(119000);
      expect(h.closed, isEmpty);
      h.pipeline.tick(120000);
      expect(h.closed, hasLength(1));
      expect(h.closed.single.reason, SessionCloseReason.idle);
    });

    test('an idle-closed session ends at the last press, not at expiry', () {
      // Ending at expiry would inflate every session by the idle timeout.
      final h = Harness(idleTimeoutMs: 120000);
      h.type(vkA, 0);
      h.type(vkB, 5000);
      h.pipeline.tick(130000);

      final s = h.closed.single;
      expect(s.endedAtMs, 5000);
      expect(s.wallClockMs, 5000);
      expect(s.wallClockMs, lessThan(120000));
    });

    test('typing after a timeout starts a new session', () {
      final h = Harness(idleTimeoutMs: 60000);
      h.type(vkA, 0);
      h.pipeline.tick(61000);
      expect(h.closed, hasLength(1));

      h.type(vkB, 62000);
      expect(h.sessionizer.hasActiveSession, isTrue);
      expect(h.sessionizer.sessionStartedAtMs, 62000);
    });

    test('lock closes the session', () {
      final h = Harness();
      h.type(vkA, 0);
      h.pipeline.process([
        RawRecord.lifecycle(reason: LifecycleReason.lock, timestampMs: 5000),
      ]);
      expect(h.closed.single.reason, SessionCloseReason.lock);
    });

    test('suspend closes the session — no 9-hour overnight sessions', () {
      final h = Harness();
      h.type(vkA, 0);
      h.pipeline.process([
        RawRecord.lifecycle(reason: LifecycleReason.suspend, timestampMs: 9000),
      ]);
      expect(h.closed.single.reason, SessionCloseReason.suspend);
      expect(h.closed.single.wallClockMs, 9000);
    });

    test('shutdown and logoff close the session', () {
      for (final r in [LifecycleReason.shutdown, LifecycleReason.logoff]) {
        final h = Harness();
        h.type(vkA, 0);
        h.pipeline
            .process([RawRecord.lifecycle(reason: r, timestampMs: 1000)]);
        expect(h.closed.single.reason, SessionCloseReason.shutdown);
      }
    });

    test('unlock and resume do not close anything', () {
      final h = Harness();
      h.type(vkA, 0);
      h.pipeline.process([
        RawRecord.lifecycle(reason: LifecycleReason.unlock, timestampMs: 100),
        RawRecord.lifecycle(reason: LifecycleReason.resume, timestampMs: 200),
      ]);
      expect(h.closed, isEmpty);
      expect(h.sessionizer.hasActiveSession, isTrue);
    });

    test('pausing closes the session', () {
      final h = Harness();
      h.type(vkA, 0);
      h.pipeline.mode = TrackingMode.paused;
      expect(h.closed.single.reason, SessionCloseReason.pause);
    });
  });

  group('application segmentation — PRD §10.2', () {
    test('switching applications does not end the session', () {
      final h = Harness();
      h.pipeline
          .process([RawRecord.foreground(slot: 1, timestampMs: 0)]);
      h.type(vkA, 100);
      h.pipeline
          .process([RawRecord.foreground(slot: 2, timestampMs: 200)]);
      h.type(vkB, 300);
      h.pipeline
          .process([RawRecord.foreground(slot: 1, timestampMs: 400)]);
      h.type(vkA, 500);

      expect(h.closed, isEmpty, reason: 'Word -> Browser -> Word is one session');
      expect(h.sessionizer.hasActiveSession, isTrue);
    });

    test('activity is partitioned into per-application segments', () {
      final h = Harness();
      h.pipeline.process([RawRecord.foreground(slot: 1, timestampMs: 0)]);
      h.type(vkA, 100);
      h.type(vkB, 200);
      h.pipeline.process([RawRecord.foreground(slot: 2, timestampMs: 300)]);
      h.type(vkA, 400);
      h.pipeline.process([RawRecord.foreground(slot: 1, timestampMs: 500)]);
      h.type(vkA, 600);

      h.sessionizer.close(SessionCloseReason.exit, 700);

      final s = h.closed.single;
      expect(s.segments, hasLength(3));
      expect(s.segments[0].applicationSlot, 1);
      expect(s.segments[0].totalPresses, 2);
      expect(s.segments[1].applicationSlot, 2);
      expect(s.segments[1].totalPresses, 1);
      expect(s.segments[2].applicationSlot, 1);
      expect(s.segments[2].totalPresses, 1);
      expect(s.totalPresses, 4);
    });

    test('empty segments are never persisted', () {
      final h = Harness();
      h.pipeline.process([RawRecord.foreground(slot: 1, timestampMs: 0)]);
      h.type(vkA, 100);
      // Foreground churn with no typing in between.
      h.pipeline.process([
        RawRecord.foreground(slot: 2, timestampMs: 200),
        RawRecord.foreground(slot: 3, timestampMs: 210),
        RawRecord.foreground(slot: 1, timestampMs: 220),
      ]);
      h.type(vkB, 300);
      h.sessionizer.close(SessionCloseReason.exit, 400);

      expect(h.closed.single.segments, hasLength(2));
    });
  });

  group('exclusions — PRD FR-EXC-002', () {
    test('activity in an excluded application is dropped entirely', () {
      final h = Harness(excludedSlots: {99});
      h.pipeline.process([RawRecord.foreground(slot: 99, timestampMs: 0)]);
      h.type(vkA, 100);
      h.type(vkB, 200);

      expect(h.sessionizer.hasActiveSession, isFalse);
      expect(h.buffer.delta.totalPresses, 0,
          reason: 'not counted globally either');
      expect(h.pipeline.droppedExcluded, 2);
    });

    test('leaving an excluded application resumes collection', () {
      final h = Harness(excludedSlots: {99});
      h.pipeline.process([RawRecord.foreground(slot: 99, timestampMs: 0)]);
      h.type(vkA, 100);
      h.pipeline.process([RawRecord.foreground(slot: 1, timestampMs: 200)]);
      h.type(vkB, 300);

      expect(h.buffer.delta.totalPresses, 1);
      expect(h.sessionizer.hasActiveSession, isTrue);
    });
  });

  group('tracking modes', () {
    test('paused collects nothing', () {
      final h = Harness();
      h.pipeline.mode = TrackingMode.paused;
      h.type(vkA, 100);
      expect(h.buffer.delta.totalPresses, 0);
      expect(h.sessionizer.hasActiveSession, isFalse);
    });

    test('private mode counts keys but writes no application', () {
      final h = Harness();
      h.pipeline.mode = TrackingMode.private;
      h.pipeline.process([RawRecord.foreground(slot: 7, timestampMs: 0)]);
      h.type(vkA, 100);
      h.sessionizer.close(SessionCloseReason.exit, 200);

      final s = h.closed.single;
      expect(s.totalPresses, 1);
      expect(s.segments.single.applicationSlot, isNull);
    });
  });

  group('duplicate suppression across hook re-arm — TDD §4.4', () {
    test('records from a superseded generation are discarded', () {
      final h = Harness();
      h.type(vkA, 100, gen: 1);
      h.type(vkB, 200, gen: 2); // new hook takes over
      h.type(vkA, 210, gen: 1); // straggler from the old hook

      expect(h.buffer.delta.totalPresses, 2);
      expect(h.pipeline.droppedDuplicates, 2, reason: 'the down and the up');
    });

    test('a re-arm does not lose the current session', () {
      final h = Harness();
      h.type(vkA, 100, gen: 1);
      h.type(vkB, 200, gen: 2);
      expect(h.sessionizer.hasActiveSession, isTrue);
      expect(h.closed, isEmpty);
    });
  });

  group('injected input — PRD FR-CAP-006', () {
    test('injected events are excluded by default', () {
      final h = Harness();
      h.pipeline.process([
        RawRecord.keyDown(virtualKey: vkA, timestampMs: 100, injected: true),
      ]);
      expect(h.buffer.delta.totalPresses, 0);
      expect(h.pipeline.droppedInjected, 1);
    });
  });

  group('counter correctness', () {
    test('character, correction and total counts are classified correctly', () {
      final h = Harness();
      h.type(vkA, 100);
      h.type(vkSpace, 200);
      h.type(vkB, 300);
      h.type(vkBackspace, 400);
      h.type(vkLeftArrow, 500, ext: true); // navigation: not a character

      final d = h.buffer.delta;
      expect(d.totalPresses, 5);
      expect(d.characterLikePresses, 3, reason: 'A, Space, B');
      expect(d.correctionPresses, 1);
    });

    test('held Backspace counts once — the metric-corrupting case', () {
      final h = Harness();
      h.pipeline.process([
        RawRecord.keyDown(virtualKey: vkBackspace, timestampMs: 0),
        for (var ts = 500; ts <= 2000; ts += 33)
          RawRecord.keyDown(virtualKey: vkBackspace, timestampMs: ts),
        RawRecord.keyUp(virtualKey: vkBackspace, timestampMs: 2100),
      ]);

      expect(h.buffer.delta.correctionPresses, 1);
      expect(h.buffer.delta.dailyKeyPresses['Backspace'], 1);
    });

    test('chords are recorded in canonical order', () {
      final h = Harness();
      h.pipeline.process([
        RawRecord.keyDown(virtualKey: vkCtrl, timestampMs: 0),
        RawRecord.keyDown(virtualKey: vkShift, timestampMs: 10, scanCode: 0x2A),
        RawRecord.keyDown(virtualKey: 0x53, timestampMs: 20), // S
        RawRecord.keyUp(virtualKey: 0x53, timestampMs: 30),
      ]);
      expect(h.buffer.delta.chordCounts['Ctrl+Shift+KeyS'], 1);
    });

    test('per-key counts sum to the total — PRD §8.7', () {
      final h = Harness();
      for (var i = 0; i < 20; i++) {
        h.type(vkA + (i % 5), 100 * i);
      }
      final d = h.buffer.delta;
      final sum = d.dailyKeyPresses.values.fold(0, (a, b) => a + b);
      expect(sum, d.totalPresses);
    });

    test('session totals equal the sum of their segments — PRD §8.7', () {
      final h = Harness();
      h.pipeline.process([RawRecord.foreground(slot: 1, timestampMs: 0)]);
      h.type(vkA, 100);
      h.type(vkSpace, 200);
      h.pipeline.process([RawRecord.foreground(slot: 2, timestampMs: 300)]);
      h.type(vkB, 400);
      h.type(vkBackspace, 500);
      h.sessionizer.close(SessionCloseReason.exit, 600);

      final s = h.closed.single;
      expect(s.segments.fold(0, (a, x) => a + x.totalPresses), s.totalPresses);
      expect(s.segments.fold(0, (a, x) => a + x.characterLikePresses),
          s.characterLikePresses);
      expect(s.segments.fold(0, (a, x) => a + x.correctionPresses),
          s.correctionPresses);
    });

    test('active time never exceeds wall-clock time — PRD §8.7', () {
      final h = Harness();
      h.type(vkA, 0);
      h.type(vkB, 30000); // long gap
      h.type(vkA, 60000);
      h.sessionizer.close(SessionCloseReason.exit, 60100);

      final s = h.closed.single;
      expect(s.activeTypingMs, lessThanOrEqualTo(s.wallClockMs));
    });
  });
}
