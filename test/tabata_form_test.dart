import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  testWidgets('creating a Tabata with the defaults lists "Tabata 20/10 × 8"', (
    tester,
  ) async {
    await launchApp(tester);

    await createTabata(tester);

    expect(find.text('Tabata 20/10 × 8'), findsOneWidget);
    expect(find.textContaining('No Workouts yet'), findsNothing);
  });

  testWidgets('the Tabata form shows the total time, with no final rest', (
    tester,
  ) async {
    await launchApp(tester);
    await openForm(tester, 'Tabata');

    // Defaults 20/10 × 8: 8 × 20s work + 7 × 10s rest.
    expect(find.text('Total time 3:50'), findsOneWidget);

    await enterField(tester, 'Work (s)', '30');
    await enterField(tester, 'Rest (s)', '30');
    await enterField(tester, 'Rounds', '10');

    expect(find.text('Total time 9:30'), findsOneWidget);
  });

  testWidgets('a non-default Tabata is listed under its automatic name', (
    tester,
  ) async {
    await launchApp(tester);

    await createTabata(tester, workSeconds: 40, restSeconds: 20, rounds: 10);

    expect(find.text('Tabata 40/20 × 10'), findsOneWidget);
  });

  for (final field in ['Work (s)', 'Rest (s)', 'Rounds']) {
    for (final value in ['0', '']) {
      testWidgets('a Tabata with "$value" in $field cannot be saved', (
        tester,
      ) async {
        await launchApp(tester);
        await openForm(tester, 'Tabata');

        await enterField(tester, field, value);
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(find.text('Must be at least 1'), findsOneWidget);
        expect(find.text('Save'), findsOneWidget, reason: 'still on the form');

        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.textContaining('No Workouts yet'), findsOneWidget);
      });
    }
  }

  testWidgets('a Tabata of 1s work, 1s rest and 1 Round is valid', (
    tester,
  ) async {
    await launchApp(tester);

    await createTabata(tester, workSeconds: 1, restSeconds: 1, rounds: 1);

    expect(find.text('Tabata 1/1 × 1'), findsOneWidget);
  });
}
