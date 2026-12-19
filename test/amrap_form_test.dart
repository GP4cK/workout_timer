import 'package:flutter_test/flutter_test.dart';

import 'support/amrap.dart';
import 'support/harness.dart';

void main() {
  testWidgets('creating an AMRAP with the default duration lists '
      '"AMRAP 30 min"', (tester) async {
    await launchApp(tester);

    await createAmrap(tester);

    expect(find.text('AMRAP 30 min'), findsOneWidget);
    expect(find.textContaining('No Workouts yet'), findsNothing);
  });

  testWidgets('an AMRAP is listed under its automatic name', (tester) async {
    await launchApp(tester);

    await createAmrap(tester, minutes: 12);

    expect(find.text('AMRAP 12 min'), findsOneWidget);
  });

  testWidgets('the AMRAP name follows the duration until the athlete renames '
      'it, and Notes are saved', (tester) async {
    await launchApp(tester);
    await openForm(tester, 'AMRAP');

    expect(fieldText(tester, 'Name'), 'AMRAP 30 min');
    await enterField(tester, 'Duration (min)', '20');
    expect(fieldText(tester, 'Name'), 'AMRAP 20 min');

    await enterField(tester, 'Name', 'Kettlebell carver');
    await enterField(tester, 'Duration (min)', '25');
    expect(fieldText(tester, 'Name'), 'Kettlebell carver');

    await enterField(tester, 'Notes', 'Swings / presses');
    await saveForm(tester);

    expect(find.text('Kettlebell carver'), findsOneWidget);
    expect(find.text('Swings / presses'), findsOneWidget);
  });

  for (final value in ['0', '']) {
    testWidgets('an AMRAP with "$value" as its duration cannot be saved', (
      tester,
    ) async {
      await launchApp(tester);
      await openForm(tester, 'AMRAP');

      await enterField(tester, 'Duration (min)', value);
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

  testWidgets('Edit and Duplicate work for an AMRAP', (tester) async {
    await launchApp(tester);
    await createAmrap(tester, minutes: 20);

    await chooseFromWorkoutMenu(tester, 'AMRAP 20 min', 'Edit');
    expect(find.text('Edit AMRAP'), findsOneWidget);
    expect(fieldText(tester, 'Duration (min)'), '20');
    await enterField(tester, 'Duration (min)', '30');
    await enterField(tester, 'Notes', 'Swings / presses');
    await saveForm(tester);

    expect(find.text('AMRAP 30 min'), findsOneWidget);
    expect(find.text('AMRAP 20 min'), findsNothing);

    await chooseFromWorkoutMenu(tester, 'AMRAP 30 min', 'Duplicate');
    expect(find.text('Duplicate AMRAP'), findsOneWidget);
    expect(fieldText(tester, 'Duration (min)'), '30');
    expect(fieldText(tester, 'Notes'), 'Swings / presses');
    await enterField(tester, 'Duration (min)', '12');
    await saveForm(tester);

    expect(find.text('AMRAP 30 min'), findsOneWidget);
    expect(find.text('AMRAP 12 min'), findsOneWidget);
  });
}
