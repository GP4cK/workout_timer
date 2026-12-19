import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  testWidgets('starting a Tabata shows a 5s Get Ready in Tiger Flame', (
    tester,
  ) async {
    await launchApp(tester);
    await createTabata(tester);

    await startWorkout(tester, 'Tabata 20/10 × 8');

    expect(find.text('GET READY'), findsOneWidget);
    expect(find.text('0:05'), findsOneWidget);
    expect(runScreenColour(tester), tigerFlame);

    await elapse(tester, 4.5);
    expect(find.text('GET READY'), findsOneWidget);
    expect(find.text('0:01'), findsOneWidget);
  });

  testWidgets('a Tabata alternates work (Yellow) and rest (Azure Blue) with '
      'countdowns and the Round counter', (tester) async {
    await launchApp(tester);
    await createTabata(tester, workSeconds: 20, restSeconds: 10, rounds: 3);
    await startWorkout(tester, 'Tabata 20/10 × 3');

    await elapse(tester, 5);
    expect(find.text('WORK'), findsOneWidget);
    expect(runScreenColour(tester), yellow);
    expect(find.text('0:20'), findsOneWidget);
    expectRound(1, of: 3);

    await elapse(tester, 1);
    expect(find.text('0:19'), findsOneWidget);

    await elapse(tester, 19);
    expect(find.text('REST'), findsOneWidget);
    expect(runScreenColour(tester), azureBlue);
    expect(find.text('0:10'), findsOneWidget);
    expectRound(1, of: 3);

    await elapse(tester, 9.5);
    expect(find.text('REST'), findsOneWidget);
    expect(find.text('0:01'), findsOneWidget);

    await elapse(tester, 0.5);
    expect(find.text('WORK'), findsOneWidget);
    expect(runScreenColour(tester), yellow);
    expect(find.text('0:20'), findsOneWidget);
    expectRound(2, of: 3);

    await elapse(tester, 30);
    expect(find.text('WORK'), findsOneWidget);
    expectRound(3, of: 3);
  });

  testWidgets('text is white on Get Ready (Tiger Flame) and rest (Azure '
      'Blue), and black on work (Yellow)', (tester) async {
    await launchApp(tester);
    await createTabata(tester, workSeconds: 20, restSeconds: 10, rounds: 3);
    await startWorkout(tester, 'Tabata 20/10 × 3');

    expect(runScreenTextColour(tester, 'GET READY'), Colors.white);
    expect(runScreenTextColour(tester, '0:05'), Colors.white);

    await elapse(tester, 5);
    expect(runScreenTextColour(tester, 'WORK'), Colors.black);
    expect(runScreenTextColour(tester, '0:20'), Colors.black);

    await elapse(tester, 20);
    expect(runScreenTextColour(tester, 'REST'), Colors.white);
    expect(runScreenTextColour(tester, '0:10'), Colors.white);
  });

  // In the test font every glyph is a 1em square, so "0:05" at 100px with
  // -2px letter spacing is naturally 392 × 100.
  testWidgets('the clock fills the width and stretches to at most 1.4× its '
      'natural height', (tester) async {
    await launchApp(tester);
    await createTabata(tester);
    await startWorkout(tester, 'Tabata 20/10 × 8');

    final clock = tester.getRect(onRunScreen(find.text('0:05')));
    // The screen's width less 8px of padding each side.
    expect(clock.width, moreOrLessEquals(344, epsilon: 0.1));
    // There is room for more, so the stretch caps at 1.4 × 344 × 100 / 392.
    expect(clock.height, moreOrLessEquals(122.86, epsilon: 0.1));
  });

  testWidgets('on a short, wide screen the clock stretches only as tall as '
      'there is room for', (tester) async {
    await launchApp(tester, screen: const Size(1000, 480));
    await createTabata(tester);
    await startWorkout(tester, 'Tabata 20/10 × 8');

    final clock = tester.getRect(onRunScreen(find.text('0:05')));
    expect(clock.width, moreOrLessEquals(984, epsilon: 0.1));
    // Below the 1.4 × 984 × 100 / 392 cap, and yet no overflow.
    expect(clock.height, lessThan(300));
    expect(clock.height, greaterThan(100));
  });

  testWidgets('skipping fake time forward by any amount lands on the right '
      'phase and clock', (tester) async {
    await launchApp(tester);
    await createTabata(tester, workSeconds: 30, restSeconds: 15, rounds: 10);
    await startWorkout(tester, 'Tabata 30/15 × 10');

    // Get Ready 5s, then Rounds of 45s. 5 + 3 × 45 + 37 = 177s is Round 4,
    // 7s into its rest: 8s of rest left.
    await elapse(tester, 177);
    expect(find.text('REST'), findsOneWidget);
    expect(runScreenColour(tester), azureBlue);
    expect(find.text('0:08'), findsOneWidget);
    expectRound(4, of: 10);

    // One big jump to 5 + 8 × 45 + 12.3 = 377.3s: Round 9, 17.7s of work left.
    await elapse(tester, 200.3);
    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('0:18'), findsOneWidget);
    expectRound(9, of: 10);
  });

  testWidgets('a Tabata ends right after the final Round\'s work, with no '
      'rest, on an end screen showing total time and Rounds completed', (
    tester,
  ) async {
    await launchApp(tester);
    await createTabata(tester, workSeconds: 20, restSeconds: 10, rounds: 2);
    await startWorkout(tester, 'Tabata 20/10 × 2');

    // Get Ready 5s + 20 work + 10 rest + 20 work = 55s.
    await elapse(tester, 54.9);
    expect(find.text('WORK'), findsOneWidget);
    expectRound(2, of: 2);

    await elapse(tester, 0.1);
    expect(find.text('REST'), findsNothing);
    expect(find.text('Total time'), findsOneWidget);
    expect(find.text('0:50'), findsOneWidget, reason: 'excludes Get Ready');
    expect(find.text('Rounds completed'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    // The end screen stays put however long it is left open.
    await elapse(tester, 60);
    expect(find.text('0:50'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('New Workout'), findsOneWidget);
    expect(find.text('Tabata 20/10 × 2'), findsOneWidget);
  });

  testWidgets('Stop asks for confirmation; Cancel keeps the run going', (
    tester,
  ) async {
    await launchApp(tester);
    await createTabata(tester);
    await startWorkout(tester, 'Tabata 20/10 × 8');
    await elapse(tester, 10);

    await tester.tap(find.byTooltip('Stop'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Stop the Workout?'), findsOneWidget);

    await elapse(tester, 3);
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // The run kept going while the dialog was open: 13.5s in is 11.5s of work.
    expect(find.text('Stop the Workout?'), findsNothing);
    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('0:12'), findsOneWidget);
    expectRound(1, of: 8);
  });

  testWidgets('Stop then Confirm returns Home without an end screen', (
    tester,
  ) async {
    await launchApp(tester);
    await createTabata(tester);
    await startWorkout(tester, 'Tabata 20/10 × 8');
    await elapse(tester, 10);

    await tester.tap(find.byTooltip('Stop'));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Stop'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('New Workout'), findsOneWidget);
    expect(find.text('Tabata 20/10 × 8'), findsOneWidget);
    expect(find.text('Total time'), findsNothing);

    // Nothing pops up later either.
    await elapse(tester, 300);
    expect(find.text('Total time'), findsNothing);
    expect(find.byTooltip('New Workout'), findsOneWidget);
  });
}
