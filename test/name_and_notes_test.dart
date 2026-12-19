import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  testWidgets('the name follows the parameters while the athlete has not '
      'edited it', (tester) async {
    await launchApp(tester);
    await openTabataForm(tester);

    expect(fieldText(tester, 'Name'), 'Tabata 20/10 × 8');

    await enterField(tester, 'Work (s)', '40');
    await enterField(tester, 'Rest (s)', '20');
    await enterField(tester, 'Rounds', '10');

    expect(fieldText(tester, 'Name'), 'Tabata 40/20 × 10');
  });

  testWidgets('once the athlete types their own name, it is kept when the '
      'parameters change and the Workout is saved under it', (tester) async {
    await launchApp(tester);
    await openTabataForm(tester);

    await enterField(tester, 'Name', 'Arm + core carver');
    await enterField(tester, 'Rounds', '10');
    expect(fieldText(tester, 'Name'), 'Arm + core carver');

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Arm + core carver'), findsOneWidget);
    expect(find.text('Tabata 20/10 × 10'), findsNothing);
  });

  testWidgets('clearing the name goes back to the automatic name', (
    tester,
  ) async {
    await launchApp(tester);
    await openTabataForm(tester);

    await enterField(tester, 'Name', 'Arm + core carver');
    await enterField(tester, 'Name', '');
    await enterField(tester, 'Rounds', '10');
    expect(fieldText(tester, 'Name'), 'Tabata 20/10 × 10');
  });

  testWidgets('a Workout saved with an empty name gets the automatic name', (
    tester,
  ) async {
    await launchApp(tester);
    await openTabataForm(tester);

    await enterField(tester, 'Name', '  ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Tabata 20/10 × 8'), findsOneWidget);
  });

  testWidgets('Home previews the Notes so similar Workouts can be told apart', (
    tester,
  ) async {
    await launchApp(tester);

    await createTabata(tester, notes: 'Swings / presses\nSquats / push ups');
    await createTabata(tester, notes: 'Halos / pullovers');

    expect(find.text('Tabata 20/10 × 8'), findsNWidgets(2));
    expect(find.textContaining('Swings / presses'), findsOneWidget);
    expect(find.textContaining('Halos / pullovers'), findsOneWidget);
  });
}
