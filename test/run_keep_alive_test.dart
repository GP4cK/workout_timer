import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  testWidgets('starting a Workout keeps the screen awake', (tester) async {
    final app = await launchApp(tester);
    await createTabata(tester);
    expect(app.keepAlive.isActive, isFalse);

    await startWorkout(tester, 'Tabata 20/10 × 8');

    expect(app.keepAlive.isActive, isTrue);
  });

  testWidgets('the phone returns to normal as soon as the run ends', (
    tester,
  ) async {
    final app = await launchApp(tester);
    await createTabata(tester, workSeconds: 20, restSeconds: 10, rounds: 2);
    await startWorkout(tester, 'Tabata 20/10 × 2');

    // Get Ready 5s + 20 + 10 + 20 = 55s; the run ends with the last work.
    await elapse(tester, 54.5);
    expect(app.keepAlive.isActive, isTrue);

    await elapse(tester, 0.5);
    expect(find.text('Total time'), findsOneWidget);
    expect(app.keepAlive.isActive, isFalse);
  });

  testWidgets('cancelling Stop keeps the screen awake; confirming Stop returns '
      'the phone to normal', (tester) async {
    final app = await launchApp(tester);
    await createTabata(tester);
    await startWorkout(tester, 'Tabata 20/10 × 8');
    await elapse(tester, 10);

    await tester.tap(find.byTooltip('Stop'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(app.keepAlive.isActive, isTrue);

    await tester.tap(find.byTooltip('Stop'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Stop'));
    await tester.pumpAndSettle();
    expect(find.text('Tabata 20/10 × 8'), findsOneWidget);
    expect(app.keepAlive.isActive, isFalse);
  });
}
