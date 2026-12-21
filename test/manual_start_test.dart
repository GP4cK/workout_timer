import 'package:flutter_test/flutter_test.dart';

import 'support/amrap.dart';
import 'support/harness.dart';

void main() {
  testWidgets('waiting on a Workout does not advance the timer or play cues', (
    tester,
  ) async {
    final app = await launchApp(tester);
    await createTabata(tester, workSeconds: 20, restSeconds: 10, rounds: 2);
    await setGetReady(tester, 10);

    await openWorkout(tester, 'Tabata 20/10 × 2');
    expect(find.text('READY'), findsOneWidget);
    expect(find.text('0:10'), findsOneWidget);
    expect(app.keepAlive.isActive, isFalse);

    await elapse(tester, 120);
    expect(find.text('READY'), findsOneWidget);
    expect(find.text('0:10'), findsOneWidget);
    expect(find.text('START'), findsOneWidget);
    expect(app.cuePlayer.cues, isEmpty);
    expect(app.keepAlive.isActive, isFalse);

    await pressStart(tester);
    expect(find.text('START'), findsNothing);
    expect(find.text('GET READY'), findsOneWidget);
    expect(find.text('0:10'), findsOneWidget);
    expect(app.keepAlive.isActive, isTrue);

    await elapse(tester, 9.9);
    expect(find.text('GET READY'), findsOneWidget);
    expect(app.cuePlayer.cues, isEmpty);
    await elapse(tester, 0.1);
    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('0:20'), findsOneWidget);
    expect(app.cuePlayer.cues, [RecordedCue.phaseStart]);

    await elapse(tester, 50);
    expect(find.text('Total time'), findsOneWidget);
    expect(find.text('0:50'), findsOneWidget);
    expect(app.keepAlive.isActive, isFalse);
  });

  testWidgets('an unstarted Workout can be closed and opened again', (
    tester,
  ) async {
    final app = await launchApp(tester);
    await createAmrap(tester, minutes: 1);
    await openWorkout(tester, 'AMRAP 1 min');

    await tapAnywhere(tester);
    await elapse(tester, 120);
    expect(find.text('READY'), findsOneWidget);
    expect(onRunScreen(find.text('0')), findsOneWidget);
    expect(find.text('UNDO'), findsNothing);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('New Workout'), findsOneWidget);
    expect(app.cuePlayer.cues, isEmpty);
    expect(app.keepAlive.isActive, isFalse);

    await openWorkout(tester, 'AMRAP 1 min');
    expect(find.text('READY'), findsOneWidget);
    await pressStart(tester);
    await elapse(tester, 5);
    expect(find.text('WORK'), findsOneWidget);
    expect(onRunScreen(find.text('0')), findsOneWidget);
  });
}
