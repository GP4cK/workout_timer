import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/cues.dart';
import 'package:workout_timer/workout/in_memory_workout_store.dart';
import 'package:workout_timer/workout/workout.dart';

import 'support/harness.dart';

void main() {
  testWidgets('a Tabata 5/3 × 2 ticks 3-2-1 before every transition, sounds '
      'each phase start and ends with one end cue', (tester) async {
    final app = await launchWithTabata53(tester);
    await startWorkout(tester, 'Tabata 5/3 × 2');

    // Get Ready 0–5s, work 5–10s, rest 10–13s, work 13–18s, done at 18s.
    num now = 0;
    Future<void> expectCuesAt(num second, List<RecordedCue> expected) async {
      await elapse(tester, second - now);
      now = second;
      expect(app.cuePlayer.cues, expected, reason: 'at ${second}s');
    }

    await expectCuesAt(1.95, []);
    await expectCuesAt(2, [tick]);
    await expectCuesAt(3, [tick, tick]);
    await expectCuesAt(4, [tick, tick, tick]);
    await expectCuesAt(4.95, [tick, tick, tick]);
    await expectCuesAt(5, [tick, tick, tick, go]);
    await expectCuesAt(7, [tick, tick, tick, go, tick]);
    await expectCuesAt(9, [tick, tick, tick, go, tick, tick, tick]);
    await expectCuesAt(10, [tick, tick, tick, go, tick, tick, tick, go]);
    // The 3s rest starts with its phase-start sound rather than a tick on
    // top of it: only 2 and 1 tick.
    await expectCuesAt(12, [...firstRound, go, tick, tick]);
    await expectCuesAt(13, [...firstRound, go, tick, tick, go]);
    await expectCuesAt(17, [...firstRound, ...restToWork, tick, tick, tick]);
    await expectCuesAt(18, [
      ...firstRound,
      ...restToWork,
      tick,
      tick,
      tick,
      end,
    ]);
    expect(find.text('Total time'), findsOneWidget);

    // Nothing more once done.
    await expectCuesAt(60, fullSequence);
  });

  for (final (description, jumps) in [
    ('one jump past the end', [100]),
    ('uneven jumps across transitions', [0.7, 7.3, 4.45, 0.05, 2.9, 3.6, 40]),
    ('jumps landing exactly on cue instants', [2, 3, 5, 3, 0.5, 4.5, 60]),
  ]) {
    testWidgets('skipping fake time forward ($description) never repeats or '
        'drops a cue', (tester) async {
      final app = await launchWithTabata53(tester);
      await startWorkout(tester, 'Tabata 5/3 × 2');

      for (final seconds in jumps) {
        await elapse(tester, seconds);
      }

      expect(app.cuePlayer.cues, fullSequence);
      expect(find.text('Total time'), findsOneWidget);
    });
  }

  testWidgets('stopping a run (confirmed) plays no further cues', (
    tester,
  ) async {
    final app = await launchWithTabata53(tester);
    await startWorkout(tester, 'Tabata 5/3 × 2');

    await elapse(tester, 1.5);
    await tester.tap(find.byTooltip('Stop'));
    await tester.pump();
    await tester.pump();
    // The run keeps going while the dialog is open.
    await elapse(tester, 0.6);
    expect(app.cuePlayer.cues, [tick]);

    // Confirm just before the next tick is due, at 3s.
    await elapse(tester, 0.85);
    await tester.tap(find.widgetWithText(FilledButton, 'Stop'));
    await tester.pumpAndSettle();
    expect(find.text('Workouts'), findsOneWidget);

    await elapse(tester, 60);
    expect(app.cuePlayer.cues, [tick]);
  });
}

/// Launches the app with a saved Tabata 5/3 × 2. Its 3s rest is off the
/// form's 5-second steps, as a Workout saved before them may be, and is
/// shorter than the 3-2-1.
Future<TestApp> launchWithTabata53(WidgetTester tester) async {
  final store = InMemoryWorkoutStore();
  await store.save(
    const Workout(
      id: 'tabata-5-3',
      name: 'Tabata 5/3 × 2',
      params: TabataParams(
        work: Duration(seconds: 5),
        rest: Duration(seconds: 3),
        rounds: 2,
      ),
    ),
  );
  final app = TestApp(store: store);
  await app.pump(tester);
  return app;
}

/// Get Ready's 3-2-1, work starts, work's 3-2-1.
const firstRound = [tick, tick, tick, go, tick, tick, tick];

/// Rest starts, its 2-1, work starts.
const restToWork = [go, tick, tick, go];

/// Every cue of a Tabata 5/3 × 2 with a 5s Get Ready, in order.
const fullSequence = [...firstRound, ...restToWork, tick, tick, tick, end];
