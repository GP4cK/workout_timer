import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  testWidgets('the name follows the parameters while the athlete has not '
      'edited it', (tester) async {
    await launchApp(tester);
    await openForm(tester, 'Tabata');

    expect(fieldText(tester, 'Name'), 'Tabata 20/10 × 8');

    await enterField(tester, 'Work (s)', '40');
    await enterField(tester, 'Rest (s)', '20');
    await enterField(tester, 'Rounds', '10');

    expect(fieldText(tester, 'Name'), 'Tabata 40/20 × 10');
  });

  testWidgets('once the athlete types their own name, it is kept when the '
      'parameters change and the Workout is saved under it', (tester) async {
    await launchApp(tester);
    await openForm(tester, 'Tabata');

    await enterField(tester, 'Name', 'Arm + core carver');
    await enterField(tester, 'Rounds', '10');
    expect(fieldText(tester, 'Name'), 'Arm + core carver');

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Arm + core carver'), findsOneWidget);
    expect(find.text('Tabata 20/10 × 10'), findsNothing);
  });

  testWidgets('clearing the name goes back to the automatic name', (
    tester,
  ) async {
    await launchApp(tester);
    await openForm(tester, 'Tabata');

    await enterField(tester, 'Name', 'Arm + core carver');
    await enterField(tester, 'Name', '');
    await enterField(tester, 'Rounds', '10');
    expect(fieldText(tester, 'Name'), 'Tabata 20/10 × 10');
  });

  testWidgets('a Workout saved with an empty name gets the automatic name', (
    tester,
  ) async {
    await launchApp(tester);
    await openForm(tester, 'Tabata');

    await enterField(tester, 'Name', '  ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Tabata 20/10 × 8'), findsOneWidget);
  });

  testWidgets('Home previews the Notes so similar Workouts can be told apart', (
    tester,
  ) async {
    await launchApp(tester);

    await createTabata(tester, notes: 'Swings / presses\nSquats / push ups');
    await createTabata(tester, notes: 'Halos / pullovers');

    expect(find.text('Tabata 20/10 × 8'), findsNWidgets(2));
    expect(find.textContaining('Swings / presses'), findsOneWidget);
    expect(find.textContaining('Halos / pullovers'), findsOneWidget);
  });

  testWidgets('the Notes are shown during the run', (tester) async {
    await launchApp(tester);
    await createTabata(tester, notes: '15 swings\n10 presses');
    await startWorkout(tester, 'Tabata 20/10 × 8');

    expect(find.text('GET READY'), findsOneWidget);
    expect(onRunScreen(find.text('15 swings\n10 presses')), findsOneWidget);

    await elapse(tester, 5);
    expect(find.text('WORK'), findsOneWidget);
    expect(onRunScreen(find.text('15 swings\n10 presses')), findsOneWidget);
  });

  testWidgets('long Notes fit on a small phone (360×640) without moving the '
      'Round counter or shrinking the clock much', (tester) async {
    final ladder = [
      for (var minute = 1; minute <= 30; minute++)
        'Minute $minute: ${minute + 2} swings, ${minute ~/ 2 + 1} presses',
    ].join('\n');
    await launchApp(tester, screen: smallPhoneScreen);
    await createTabata(tester, name: 'Plain');
    await createTabata(tester, name: 'Ladder', notes: ladder);

    Future<(Rect round, Rect clock)> layoutInFirstWork(String name) async {
      await startWorkout(tester, name);
      await elapse(tester, 5);
      final layout = (
        tester.getRect(onRunScreen(find.text('1'))),
        tester.getRect(onRunScreen(find.text('0:20'))),
      );
      await tester.tap(find.byTooltip('Stop'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Stop'));
      await tester.pumpAndSettle();
      return layout;
    }

    final (plainRound, plainClock) = await layoutInFirstWork('Plain');
    // Any overflow fails the test with a layout error.
    final (ladderRound, ladderClock) = await layoutInFirstWork('Ladder');

    expect(ladderRound, plainRound);
    expect(ladderClock.height, greaterThan(plainClock.height * 0.7));

    await startWorkout(tester, 'Ladder');
    final notes = tester.getRect(
      onRunScreen(find.textContaining('Minute 1: 3 swings')),
    );
    expect(notes.top, greaterThanOrEqualTo(ladderClock.bottom));
  });
}
