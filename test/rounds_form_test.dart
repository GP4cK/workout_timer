import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';
import 'support/rounds.dart';

void main() {
  testWidgets(
    'a Rounds Workout with a target is named "Rounds × N · Xs rest"',
    (tester) async {
      await launchApp(tester);

      await createRounds(tester, restSeconds: 35, targetRounds: 10);

      expect(find.text('Rounds × 10 · 35s rest'), findsOneWidget);
    },
  );

  testWidgets('an open-ended Rounds Workout is named "Rounds · Xs rest"', (
    tester,
  ) async {
    await launchApp(tester);

    await createRounds(tester, restSeconds: 45);

    expect(find.text('Rounds · 45s rest'), findsOneWidget);
  });

  testWidgets('the name follows the rest and target until renamed', (
    tester,
  ) async {
    await launchApp(tester);
    await openForm(tester, 'Rounds');

    await pickSeconds(tester, 'Rest', 35);
    expect(fieldText(tester, 'Name'), 'Rounds · 35s rest');
    await pickCount(tester, 'Target Rounds', '10');
    expect(fieldText(tester, 'Name'), 'Rounds × 10 · 35s rest');
    await pickCount(tester, 'Target Rounds', 'Open-ended');
    expect(fieldText(tester, 'Name'), 'Rounds · 35s rest');

    await enterField(tester, 'Name', 'Halos and pullovers');
    await pickSeconds(tester, 'Rest', 40);
    expect(fieldText(tester, 'Name'), 'Halos and pullovers');
  });

  testWidgets('the Target Rounds wheel starts Open-ended, then offers 1 '
      'to 99', (tester) async {
    await launchApp(tester);
    await openForm(tester, 'Rounds');

    await openWheels(tester, 'Target Rounds');

    expect(wheelItems(tester, 'count'), [
      'Open-ended',
      for (var n = 1; n <= 99; n++) '$n',
    ]);
    expect(wheelItem(tester, 'count'), 'Open-ended');
  });

  testWidgets('Edit and Duplicate work for a Rounds Workout, with or without '
      'a target', (tester) async {
    await launchApp(tester);
    await createRounds(tester, restSeconds: 35, targetRounds: 10);

    await chooseFromWorkoutMenu(tester, 'Rounds × 10 · 35s rest', 'Edit');
    expect(find.text('Edit Rounds'), findsOneWidget);
    expect(fieldText(tester, 'Rest'), '0:35');
    expect(fieldText(tester, 'Target Rounds'), '10');
    await pickCount(tester, 'Target Rounds', 'Open-ended');
    await enterField(tester, 'Notes', 'Halos · pullovers');
    await saveForm(tester);

    expect(find.text('Rounds · 35s rest'), findsOneWidget);
    expect(find.text('Rounds × 10 · 35s rest'), findsNothing);

    await chooseFromWorkoutMenu(tester, 'Rounds · 35s rest', 'Duplicate');
    expect(find.text('Duplicate Rounds'), findsOneWidget);
    expect(fieldText(tester, 'Target Rounds'), 'Open-ended');
    expect(fieldText(tester, 'Notes'), 'Halos · pullovers');
    await pickCount(tester, 'Target Rounds', '8');
    await saveForm(tester);

    expect(find.text('Rounds · 35s rest'), findsOneWidget);
    expect(find.text('Rounds × 8 · 35s rest'), findsOneWidget);
  });
}
