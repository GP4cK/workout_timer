import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  testWidgets('Settings is reachable from Home and shows a 5s Get Ready on a '
      'fresh install', (tester) async {
    await launchApp(tester);

    await openSettings(tester);

    expect(find.text('Settings'), findsOneWidget);
    expect(fieldText(tester, 'Get Ready'), '0:05');
  });

  testWidgets('with Get Ready set to 10, work starts after exactly 10s', (
    tester,
  ) async {
    await launchApp(tester);
    await createTabata(tester);
    await setGetReady(tester, 10);

    await startWorkout(tester, 'Tabata 20/10 × 8');
    expect(find.text('GET READY'), findsOneWidget);
    expect(find.text('0:10'), findsOneWidget);

    await elapse(tester, 9.9);
    expect(find.text('GET READY'), findsOneWidget);

    await elapse(tester, 0.1);
    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('0:20'), findsOneWidget);
  });

  testWidgets('Get Ready survives an app restart', (tester) async {
    final app = await launchApp(tester);
    await createTabata(tester);
    await setGetReady(tester, 15);

    // Relaunch on the same Workout Store, as after killing the app.
    await tester.pumpWidget(const SizedBox.shrink());
    await TestApp(store: app.store).pump(tester);

    await openSettings(tester);
    expect(fieldText(tester, 'Get Ready'), '0:15');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await startWorkout(tester, 'Tabata 20/10 × 8');
    expect(find.text('0:15'), findsOneWidget);
    await elapse(tester, 15);
    expect(find.text('WORK'), findsOneWidget);
  });
}
