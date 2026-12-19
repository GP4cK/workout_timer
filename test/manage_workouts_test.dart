import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  testWidgets('every Workout on Home has a ⋮ menu with Edit, Duplicate and '
      'Delete, and opening it does not start the Workout', (tester) async {
    await launchApp(tester);
    await createTabata(tester, name: 'Arm + core carver');
    await createTabata(tester, name: 'Hell mode');

    for (final name in ['Arm + core carver', 'Hell mode']) {
      await openWorkoutMenu(tester, name);

      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Duplicate'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      expect(find.text('GET READY'), findsNothing);

      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();
    }
    expect(find.text('GET READY'), findsNothing);
  });

  testWidgets('Delete asks for confirmation: Cancel keeps the Workout', (
    tester,
  ) async {
    await launchApp(tester);
    await createTabata(tester, name: 'Arm + core carver');

    await chooseFromWorkoutMenu(tester, 'Arm + core carver', 'Delete');
    expect(find.textContaining('Delete "Arm + core carver"?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Arm + core carver'), findsOneWidget);
  });

  testWidgets('Delete asks for confirmation: Delete removes the Workout', (
    tester,
  ) async {
    await launchApp(tester);
    await createTabata(tester, name: 'Arm + core carver');
    await createTabata(tester, name: 'Hell mode');

    await chooseFromWorkoutMenu(tester, 'Arm + core carver', 'Delete');
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Arm + core carver'), findsNothing);
    expect(find.text('Hell mode'), findsOneWidget);
  });

  testWidgets('deleting the last Workout brings back the empty-state hint', (
    tester,
  ) async {
    await launchApp(tester);
    await createTabata(tester);

    await chooseFromWorkoutMenu(tester, 'Tabata 20/10 × 8', 'Delete');
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.textContaining('No Workouts yet'), findsOneWidget);
  });

  testWidgets('Edit opens the form filled from the Workout and saving updates '
      'it in place', (tester) async {
    await launchApp(tester);
    await createTabata(tester, name: 'Before', notes: 'Old notes');
    await createTabata(tester, name: 'Other');

    await chooseFromWorkoutMenu(tester, 'Before', 'Edit');
    expect(fieldText(tester, 'Name'), 'Before');
    expect(fieldText(tester, 'Notes'), 'Old notes');
    expect(fieldText(tester, 'Work (s)'), '20');
    expect(fieldText(tester, 'Rest (s)'), '10');
    expect(fieldText(tester, 'Rounds'), '8');

    await enterField(tester, 'Name', 'After');
    await enterField(tester, 'Notes', 'New notes');
    await enterField(tester, 'Work (s)', '40');
    await enterField(tester, 'Rest (s)', '20');
    await enterField(tester, 'Rounds', '10');
    await saveForm(tester);

    expect(find.text('Before'), findsNothing);
    expect(find.text('After'), findsOneWidget);
    expect(find.text('New notes'), findsOneWidget);
    expect(find.text('Old notes'), findsNothing);
    expect(
      tester.getTopLeft(find.text('After')).dy,
      lessThan(tester.getTopLeft(find.text('Other')).dy),
      reason: 'updated in place, not moved to the end',
    );

    await chooseFromWorkoutMenu(tester, 'After', 'Edit');
    expect(fieldText(tester, 'Work (s)'), '40');
    expect(fieldText(tester, 'Rest (s)'), '20');
    expect(fieldText(tester, 'Rounds'), '10');
  });

  testWidgets('editing the parameters of a Workout with its automatic name '
      'updates the name', (tester) async {
    await launchApp(tester);
    await createTabata(tester);

    await chooseFromWorkoutMenu(tester, 'Tabata 20/10 × 8', 'Edit');
    await enterField(tester, 'Rounds', '10');
    await saveForm(tester);

    expect(find.text('Tabata 20/10 × 10'), findsOneWidget);
    expect(find.text('Tabata 20/10 × 8'), findsNothing);
  });

  testWidgets('Edit shows the Workout Type but offers no way to change it', (
    tester,
  ) async {
    await launchApp(tester);
    await createTabata(tester, name: 'Arm + core carver');

    await chooseFromWorkoutMenu(tester, 'Arm + core carver', 'Edit');

    expect(find.text('Edit Tabata'), findsOneWidget);
    for (final otherType in ['EMOM', 'AMRAP']) {
      expect(find.textContaining(otherType), findsNothing);
    }
  });

  testWidgets('backing out of Edit leaves the Workout unchanged', (
    tester,
  ) async {
    await launchApp(tester);
    await createTabata(tester, name: 'Arm + core carver');

    await chooseFromWorkoutMenu(tester, 'Arm + core carver', 'Edit');
    await enterField(tester, 'Name', 'Changed');
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Arm + core carver'), findsOneWidget);
    expect(find.text('Changed'), findsNothing);
  });

  testWidgets('tapping the row body still starts the Workout', (tester) async {
    await launchApp(tester);
    await createTabata(tester, name: 'Arm + core carver');

    await startWorkout(tester, 'Arm + core carver');

    expect(find.text('GET READY'), findsOneWidget);
  });
}
