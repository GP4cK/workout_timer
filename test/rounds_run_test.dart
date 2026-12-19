import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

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
}
