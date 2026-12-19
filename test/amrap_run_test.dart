import 'package:flutter_test/flutter_test.dart';

import 'support/amrap.dart';
import 'support/harness.dart';

void main() {
  testWidgets('an AMRAP is Get Ready, then a single countdown of its duration '
      'that ends exactly on time', (tester) async {
    await launchApp(tester);
    await createAmrap(tester, minutes: 1);
    await startWorkout(tester, 'AMRAP 1 min');

    expect(find.text('GET READY'), findsOneWidget);
    expect(find.text('0:05'), findsOneWidget);

    await elapse(tester, 5);
    expect(find.text('WORK'), findsOneWidget);
    expect(runScreenColour(tester), yellow);
    expect(find.text('1:00'), findsOneWidget);
    expectRoundsDone(0);
    expect(find.text('TAP ANYWHERE TO COUNT A ROUND'), findsOneWidget);

    await elapse(tester, 30);
    expect(find.text('0:30'), findsOneWidget);
    expect(runScreenColour(tester), yellow, reason: 'no rest in an AMRAP');

    await elapse(tester, 29.9);
    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('0:01'), findsOneWidget);

    await elapse(tester, 0.1);
    expect(find.text('Total time'), findsOneWidget);
    expect(find.text('1:00'), findsOneWidget, reason: 'excludes Get Ready');
    expect(find.text('Rounds completed'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('tapping anywhere counts a Round and shows its time', (
    tester,
  ) async {
    await launchApp(tester);
    await createAmrap(tester, minutes: 10);
    await startWorkout(tester, 'AMRAP 10 min');
    await elapse(tester, 5);
    expect(find.textContaining('Last Round'), findsNothing);

    await elapse(tester, 42.3);
    await tapAnywhere(tester);
    expectRoundsDone(1);
    expect(find.text('Last Round 0:42'), findsOneWidget);

    await elapse(tester, 75);
    await tapAnywhere(tester);
    expectRoundsDone(2);
    expect(find.text('Last Round 1:15'), findsOneWidget);
    // The countdown carries on: 10:00 − 1:57.3 leaves 8:02.7, shown as 8:03.
    expect(find.text('8:03'), findsOneWidget);
  });

  testWidgets('Undo takes back the last count, and the current Round\'s time '
      'resumes from before that tap', (tester) async {
    await launchApp(tester);
    await createAmrap(tester, minutes: 10);
    await startWorkout(tester, 'AMRAP 10 min');
    await elapse(tester, 5);

    await elapse(tester, 40);
    await tapAnywhere(tester);
    await elapse(tester, 10);
    await tapAnywhere(tester); // An accidental tap, 10s into Round 2.
    expectRoundsDone(2);
    expect(find.text('Last Round 0:10'), findsOneWidget);

    await elapse(tester, 5);
    await tester.tap(find.text('UNDO'));
    await tester.pump();
    expectRoundsDone(1);
    expect(find.text('Last Round 0:40'), findsOneWidget);

    // Round 2 really ends 35s after Round 1 did, the accidental tap included.
    await elapse(tester, 20);
    await tapAnywhere(tester);
    expectRoundsDone(2);
    expect(find.text('Last Round 0:35'), findsOneWidget);
  });

  testWidgets('Undo is unavailable until a Round is counted, and again once '
      'every count is undone', (tester) async {
    await launchApp(tester);
    await createAmrap(tester, minutes: 10);
    await startWorkout(tester, 'AMRAP 10 min');
    await elapse(tester, 5);

    expect(find.text('UNDO'), findsNothing);
    expect(
      onRunScreen(find.text('AMRAP 10 min')),
      findsOneWidget,
      reason: 'the band shows the Workout name when no action is available',
    );

    await elapse(tester, 30);
    await tapAnywhere(tester);
    expect(find.text('UNDO'), findsOneWidget);

    await tester.tap(find.text('UNDO'));
    await tester.pump();
    expectRoundsDone(0);
    expect(find.text('UNDO'), findsNothing);
    expect(find.textContaining('Last Round'), findsNothing);
  });

  testWidgets('taps during Get Ready and on Stop count nothing', (
    tester,
  ) async {
    await launchApp(tester);
    await createAmrap(tester, minutes: 10);
    await startWorkout(tester, 'AMRAP 10 min');

    await elapse(tester, 2);
    await tapAnywhere(tester);
    expect(find.text('GET READY'), findsOneWidget);
    expect(find.text('UNDO'), findsNothing);

    await elapse(tester, 3);
    expectRoundsDone(0);
    await elapse(tester, 10);
    await tester.tap(find.byTooltip('Stop'));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expectRoundsDone(0);
  });

  testWidgets('when time runs out a partial Round is not counted, and the end '
      'screen shows total time and Rounds completed', (tester) async {
    await launchApp(tester);
    await createAmrap(tester, minutes: 2);
    await startWorkout(tester, 'AMRAP 2 min');
    await elapse(tester, 5);

    for (var i = 0; i < 3; i++) {
      await elapse(tester, 30);
      await tapAnywhere(tester);
    }
    expectRoundsDone(3);

    // 29.9s into Round 4 when the 2 minutes run out.
    await elapse(tester, 29.9);
    expect(find.text('0:01'), findsOneWidget);
    await elapse(tester, 0.1);

    expect(find.text('Total time'), findsOneWidget);
    expect(find.text('2:00'), findsOneWidget);
    expect(find.text('Rounds completed'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    // A late tap on the end screen changes nothing.
    await tester.tapAt(const Offset(180, 300));
    await elapse(tester, 1);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('on a small phone with long Notes, the last Round time and the '
      'hint still fit below the clock, and tapping the Notes counts a Round', (
    tester,
  ) async {
    final notes = [
      for (var i = 1; i <= 20; i++) 'Station $i: 10 swings, 5 presses',
    ].join('\n');
    await launchApp(tester, screen: smallPhoneScreen);
    await createAmrap(tester, minutes: 10, notes: notes);
    await startWorkout(tester, 'AMRAP 10 min');
    await elapse(tester, 35);

    // Any overflow fails the test with a layout error.
    await tester.tap(onRunScreen(find.textContaining('Station 1:')));
    await tester.pump();
    expectRoundsDone(1);

    final clock = tester.getRect(onRunScreen(find.text('9:30')));
    final last = tester.getRect(find.text('Last Round 0:30'));
    final hint = tester.getRect(find.text('TAP ANYWHERE TO COUNT A ROUND'));
    final notesRect = tester.getRect(
      onRunScreen(find.textContaining('Station 1:')),
    );
    expect(last.top, greaterThanOrEqualTo(clock.bottom));
    expect(hint.top, greaterThanOrEqualTo(last.bottom));
    expect(notesRect.top, greaterThanOrEqualTo(hint.bottom));
  });
}

void expectRoundsDone(int count) {
  expect(onRunScreen(find.text('ROUNDS DONE')), findsOneWidget);
  expect(onRunScreen(find.text('$count')), findsOneWidget);
  expect(onRunScreen(find.text('ROUND')), findsNothing);
  expect(onRunScreen(find.textContaining('of ')), findsNothing);
}
