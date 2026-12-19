import 'package:flutter_test/flutter_test.dart';

import 'support/emom.dart';
import 'support/harness.dart';

void main() {
  testWidgets('an EMOM 3 runs 3 back-to-back 60s minutes in work colour '
      'after Get Ready, then ends with 3:00 and 3 Rounds', (tester) async {
    await launchApp(tester);
    await createEmom(tester, minutes: 3);
    await startWorkout(tester, 'EMOM 3 min');

    expect(onRunScreen(find.text('GET READY')), findsOneWidget);
    expect(runScreenColour(tester), tigerFlame);

    await elapse(tester, 5);
    expect(onRunScreen(find.text('WORK')), findsOneWidget);
    expect(runScreenColour(tester), yellow);
    expectMinute(1, of: 3);
    expect(onRunScreen(find.text('1:00')), findsOneWidget);

    // The clock counts down the seconds left in the current minute.
    await elapse(tester, 15);
    expect(onRunScreen(find.text('0:45')), findsOneWidget);
    expectMinute(1, of: 3);

    await elapse(tester, 44.5);
    expect(onRunScreen(find.text('0:01')), findsOneWidget);
    expectMinute(1, of: 3);

    // A new minute starts on the minute, with no rest in between.
    await elapse(tester, 0.5);
    expect(onRunScreen(find.text('REST')), findsNothing);
    expect(runScreenColour(tester), yellow);
    expectMinute(2, of: 3);
    expect(onRunScreen(find.text('1:00')), findsOneWidget);

    await elapse(tester, 60);
    expect(runScreenColour(tester), yellow);
    expectMinute(3, of: 3);

    await elapse(tester, 59.9);
    expectMinute(3, of: 3);

    await elapse(tester, 0.1);
    expect(find.text('Total time'), findsOneWidget);
    expect(find.text('3:00'), findsOneWidget, reason: 'excludes Get Ready');
    expect(find.text('Rounds completed'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });
}

void expectMinute(int minute, {required int of}) {
  expect(onRunScreen(find.text('MINUTE')), findsOneWidget);
  expect(onRunScreen(find.text('ROUND')), findsNothing);
  expect(onRunScreen(find.text('$minute')), findsOneWidget);
  expect(onRunScreen(find.text('of $of')), findsOneWidget);
}
