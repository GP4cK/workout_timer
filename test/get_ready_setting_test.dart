import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  testWidgets('Settings is reachable from Home and shows a 5s Get Ready on a '
      'fresh install', (tester) async {
    await launchApp(tester);

    await openSettings(tester);

    expect(find.text('Settings'), findsOneWidget);
    expect(getReadyFieldText(tester), '5');
  });

  testWidgets('with Get Ready set to 3, work starts after exactly 3s', (
    tester,
  ) async {
    await launchApp(tester);
    await createTabata(tester);
    await setGetReady(tester, 3);

    await startWorkout(tester, 'Tabata 20/10 × 8');
    expect(find.text('GET READY'), findsOneWidget);
    expect(find.text('0:03'), findsOneWidget);

    await elapse(tester, 2.9);
    expect(find.text('GET READY'), findsOneWidget);

    await elapse(tester, 0.1);
    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('0:20'), findsOneWidget);
  });

  testWidgets('Get Ready survives an app restart', (tester) async {
    final app = await launchApp(tester);
    await createTabata(tester);
    await setGetReady(tester, 8);

    // Relaunch on the same Workout Store, as after killing the app.
    await tester.pumpWidget(const SizedBox.shrink());
    await TestApp(store: app.store).pump(tester);

    await openSettings(tester);
    expect(getReadyFieldText(tester), '8');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await startWorkout(tester, 'Tabata 20/10 × 8');
    expect(find.text('0:08'), findsOneWidget);
    await elapse(tester, 8);
    expect(find.text('WORK'), findsOneWidget);
  });

  testWidgets('Get Ready below 1s cannot be saved', (tester) async {
    await launchApp(tester);
    await openSettings(tester);

    await enterField(tester, 'Get Ready (s)', '0');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Must be at least 1'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}

String getReadyFieldText(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.widgetWithText(TextFormField, 'Get Ready (s)'),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;
