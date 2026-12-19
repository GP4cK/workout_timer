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
    await openRoundsForm(tester);

    await enterField(tester, 'Rest (s)', '35');
    expect(fieldText(tester, 'Name'), 'Rounds · 35s rest');
    await enterField(tester, 'Target Rounds (optional)', '10');
    expect(fieldText(tester, 'Name'), 'Rounds × 10 · 35s rest');
    await enterField(tester, 'Target Rounds (optional)', '');
    expect(fieldText(tester, 'Name'), 'Rounds · 35s rest');

    await enterField(tester, 'Name', 'Halos and pullovers');
    await enterField(tester, 'Rest (s)', '40');
    expect(fieldText(tester, 'Name'), 'Halos and pullovers');
  });

  testWidgets('rest must be at least 1 second', (tester) async {
    final app = await launchApp(tester);
    await openRoundsForm(tester);

    await enterField(tester, 'Rest (s)', '0');
    await saveForm(tester);

    expect(find.text('Must be at least 1'), findsOneWidget);
    expect(await app.store.list(), isEmpty);
  });

  testWidgets('a target, when given, must be at least 1 Round', (tester) async {
    final app = await launchApp(tester);
    await openRoundsForm(tester);

    await enterField(tester, 'Target Rounds (optional)', '0');
    await saveForm(tester);

    expect(find.text('Must be at least 1'), findsOneWidget);
    expect(await app.store.list(), isEmpty);
  });
}
