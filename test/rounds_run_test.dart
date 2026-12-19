import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';
import 'support/rounds.dart';

void main() {
  testWidgets('a Round\'s work counts up until the athlete taps anywhere, then '
      'the rest counts down and the next Round starts automatically', (
    tester,
  ) async {
    await launchApp(tester);
    await createRounds(tester, restSeconds: 10, targetRounds: 3);
    await startWorkout(tester, 'Rounds × 3 · 10s rest');

    await elapse(tester, 5);
    expect(onRunScreen(find.text('WORK')), findsOneWidget);
    expect(runScreenColour(tester), yellow);
    expect(find.text('0:00'), findsOneWidget);
    expect(find.text('TAP ANYWHERE WHEN ROUND IS DONE'), findsOneWidget);
    expectRound(1, of: 3);

    // Work is untimed: it keeps counting up until the tap.
    await elapse(tester, 75);
    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('1:15'), findsOneWidget);

    await tapAnywhere(tester);
    expect(find.text('REST'), findsOneWidget);
    expect(runScreenColour(tester), azureBlue);
    expect(find.text('0:10'), findsOneWidget);
    expect(find.text('TAP ANYWHERE WHEN ROUND IS DONE'), findsNothing);
    expectRound(1, of: 3);

    await elapse(tester, 9.5);
    expect(find.text('REST'), findsOneWidget);
    expect(find.text('0:01'), findsOneWidget);

    await elapse(tester, 0.5);
    expect(find.text('WORK'), findsOneWidget);
    expect(runScreenColour(tester), yellow);
    expect(find.text('0:00'), findsOneWidget);
    expectRound(2, of: 3);
    expect(find.text('Last Round 1:15'), findsOneWidget);

    await elapse(tester, 42);
    expect(find.text('0:42'), findsOneWidget);
  });

  testWidgets('an open-ended Rounds Workout shows the Round with no total', (
    tester,
  ) async {
    await launchApp(tester);
    await createRounds(tester, restSeconds: 10);
    await startWorkout(tester, 'Rounds · 10s rest');

    await elapse(tester, 5);
    await tapAnywhere(tester);
    await elapse(tester, 10);

    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('ROUND'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.textContaining('of '), findsNothing);
  });

  testWidgets('Skip rest starts the next Round now', (tester) async {
    await launchApp(tester);
    await createRounds(tester, restSeconds: 30, targetRounds: 3);
    await startWorkout(tester, 'Rounds × 3 · 30s rest');
    await elapse(tester, 5 + 20);
    await tapAnywhere(tester);
    await elapse(tester, 4);

    expect(find.text('REST'), findsOneWidget);
    await tester.tap(find.text('SKIP REST'));
    await tester.pump();

    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('0:00'), findsOneWidget);
    expect(find.text('SKIP REST'), findsNothing);
    expectRound(2, of: 3);

    await elapse(tester, 30);
    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('0:30'), findsOneWidget);
    expectRound(2, of: 3);
  });

  testWidgets('Undo during the rest returns to the same Round\'s work as if '
      'the tap never happened, its time still running', (tester) async {
    await launchApp(tester);
    await createRounds(tester, restSeconds: 30, targetRounds: 3);
    await startWorkout(tester, 'Rounds × 3 · 30s rest');
    await elapse(tester, 5 + 20);
    await tapAnywhere(tester);
    await elapse(tester, 4);

    expect(find.text('REST'), findsOneWidget);
    await tester.tap(find.text('UNDO'));
    await tester.pump();

    expect(find.text('WORK'), findsOneWidget);
    expect(runScreenColour(tester), yellow);
    expect(find.text('0:24'), findsOneWidget);
    expect(find.text('UNDO'), findsNothing);
    expectRound(1, of: 3);

    // The cancelled rest doesn't come back when it would have ended.
    await elapse(tester, 36);
    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('1:00'), findsOneWidget);
    expectRound(1, of: 3);

    await tapAnywhere(tester);
    expect(find.text('REST'), findsOneWidget);
    expect(find.text('0:30'), findsOneWidget);
  });

  testWidgets('Finish mid-work ends the run without counting the partial '
      'Round', (tester) async {
    await launchApp(tester);
    await createRounds(tester, restSeconds: 10);
    await startWorkout(tester, 'Rounds · 10s rest');
    await elapse(tester, 5 + 20);
    await tapAnywhere(tester);
    await elapse(tester, 10 + 15);

    expect(find.text('WORK'), findsOneWidget);
    await tester.tap(find.text('FINISH'));
    await tester.pump();

    expect(find.text('Total time'), findsOneWidget);
    expect(find.text('0:45'), findsOneWidget);
    expect(find.text('Rounds completed'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    // The end screen stays put.
    await elapse(tester, 60);
    expect(find.text('0:45'), findsOneWidget);
  });

  testWidgets('Finish during a rest counts the Round just done', (
    tester,
  ) async {
    await launchApp(tester);
    await createRounds(tester, restSeconds: 30);
    await startWorkout(tester, 'Rounds · 30s rest');
    await elapse(tester, 5 + 20);
    await tapAnywhere(tester);
    await elapse(tester, 5);

    await tester.tap(find.text('FINISH'));
    await tester.pump();

    expect(find.text('Total time'), findsOneWidget);
    expect(find.text('0:25'), findsOneWidget);
    expect(find.text('Rounds completed'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('Finish during Get Ready ends the run with no Rounds and the '
      'end sound', (tester) async {
    final app = await launchApp(tester);
    await createRounds(tester, restSeconds: 30);
    await startWorkout(tester, 'Rounds · 30s rest');
    await elapse(tester, 1.5);
    expect(find.text('GET READY'), findsOneWidget);

    await tester.tap(find.text('FINISH'));
    await tester.pump();

    expect(find.text('Total time'), findsOneWidget);
    expect(find.text('0:00'), findsOneWidget);
    expect(find.text('Rounds completed'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(app.cuePlayer.cues, [RecordedCue.end]);

    // Get Ready's countdown and the first work never come.
    await elapse(tester, 60);
    expect(app.cuePlayer.cues, [RecordedCue.end]);
    expect(find.text('Total time'), findsOneWidget);
  });

  testWidgets('tapping Stop or a band button is not a "Round done" tap', (
    tester,
  ) async {
    await launchApp(tester);
    await createRounds(tester, restSeconds: 30, targetRounds: 3);
    await startWorkout(tester, 'Rounds × 3 · 30s rest');
    await elapse(tester, 5 + 10);

    await tester.tap(find.byTooltip('Stop'));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('0:10'), findsOneWidget);
    expectRound(1, of: 3);

    await tapAnywhere(tester);
    await tester.tap(find.text('SKIP REST'));
    await tester.pump();
    await tester.tap(find.byTooltip('Stop'));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('0:00'), findsOneWidget);
    expectRound(2, of: 3);
  });

  testWidgets('a Rounds Workout with a target of 2 ends on the tap that ends '
      'the 2nd Round\'s work, with no rest', (tester) async {
    await launchApp(tester);
    await createRounds(tester, restSeconds: 10, targetRounds: 2);
    await startWorkout(tester, 'Rounds × 2 · 10s rest');
    await elapse(tester, 5 + 20);
    await tapAnywhere(tester);
    await elapse(tester, 10 + 15);
    expectRound(2, of: 2);

    await tapAnywhere(tester);

    expect(find.text('REST'), findsNothing);
    expect(find.text('Total time'), findsOneWidget);
    expect(find.text('0:45'), findsOneWidget);
    expect(find.text('Rounds completed'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });
  testWidgets('the end screen lists each Round\'s time', (tester) async {
    await launchApp(tester);
    await createRounds(tester, restSeconds: 10, targetRounds: 3);
    await startWorkout(tester, 'Rounds × 3 · 10s rest');
    await elapse(tester, 5);

    // Round 1: 20s of work, then the full rest.
    await elapse(tester, 20);
    await tapAnywhere(tester);
    await elapse(tester, 10);
    // Round 2: an accidental tap at 30s, undone 3s later; done at 35s.
    await elapse(tester, 30);
    await tapAnywhere(tester);
    await elapse(tester, 3);
    await tester.tap(find.text('UNDO'));
    await tester.pump();
    await elapse(tester, 2);
    await tapAnywhere(tester);
    // Skip the rest after 2s. Round 3: 1:05 of work.
    await elapse(tester, 2);
    await tester.tap(find.text('SKIP REST'));
    await tester.pump();
    await elapse(tester, 65);
    await tapAnywhere(tester);

    expect(find.text('Total time'), findsOneWidget);
    expect(find.text('2:12'), findsOneWidget);
    expect(find.text('Rounds completed'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expectRoundTime(tester, 1, '0:20');
    expectRoundTime(tester, 2, '0:35');
    expectRoundTime(tester, 3, '1:05');
    expect(find.text('Round 4'), findsNothing);
  });
}

/// Expects the end screen to show [time] for Round [round].
void expectRoundTime(WidgetTester tester, int round, String time) {
  final row = find.ancestor(
    of: find.text('Round $round'),
    matching: find.byType(Row),
  );
  expect(
    find.descendant(of: row.first, matching: find.text(time)),
    findsOneWidget,
    reason: 'Round $round took $time',
  );
}
