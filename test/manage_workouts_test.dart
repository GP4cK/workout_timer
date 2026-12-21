import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/emom.dart';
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
    expect(fieldText(tester, 'Work'), '0:20');
    expect(fieldText(tester, 'Rest'), '0:10');
    expect(fieldText(tester, 'Rounds'), '8');

    await enterField(tester, 'Name', 'After');
    await enterField(tester, 'Notes', 'New notes');
    await pickSeconds(tester, 'Work', 40);
    await pickSeconds(tester, 'Rest', 20);
    await pickCount(tester, 'Rounds', '10');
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
    expect(fieldText(tester, 'Work'), '0:40');
    expect(fieldText(tester, 'Rest'), '0:20');
    expect(fieldText(tester, 'Rounds'), '10');
  });

  testWidgets('editing the parameters of a Workout with its automatic name '
      'updates the name', (tester) async {
    await launchApp(tester);
    await createTabata(tester);

    await chooseFromWorkoutMenu(tester, 'Tabata 20/10 × 8', 'Edit');
    await pickCount(tester, 'Rounds', '10');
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

  testWidgets('Duplicate opens the form pre-filled from the original and '
      'saving adds a second Workout', (tester) async {
    await launchApp(tester);
    await createTabata(
      tester,
      workSeconds: 30,
      restSeconds: 30,
      rounds: 10,
      notes: 'Swings',
    );

    await chooseFromWorkoutMenu(tester, 'Tabata 30/30 × 10', 'Duplicate');
    expect(find.text('Duplicate Tabata'), findsOneWidget);
    expect(fieldText(tester, 'Name'), 'Tabata 30/30 × 10');
    expect(fieldText(tester, 'Notes'), 'Swings');
    expect(fieldText(tester, 'Work'), '0:30');
    expect(fieldText(tester, 'Rest'), '0:30');
    expect(fieldText(tester, 'Rounds'), '10');

    await saveForm(tester);

    expect(find.text('Tabata 30/30 × 10'), findsNWidgets(2));
  });

  testWidgets('a duplicate is a separate Workout: editing it leaves the '
      'original untouched', (tester) async {
    await launchApp(tester);
    await createTabata(
      tester,
      workSeconds: 30,
      restSeconds: 30,
      rounds: 10,
      notes: 'Swings',
    );

    // "Hell mode 40/20" as a progression of 30/30.
    await chooseFromWorkoutMenu(tester, 'Tabata 30/30 × 10', 'Duplicate');
    await pickSeconds(tester, 'Work', 40);
    await pickSeconds(tester, 'Rest', 20);
    await saveForm(tester);

    expect(find.text('Tabata 30/30 × 10'), findsOneWidget);
    expect(find.text('Tabata 40/20 × 10'), findsOneWidget);

    await chooseFromWorkoutMenu(tester, 'Tabata 40/20 × 10', 'Edit');
    await enterField(tester, 'Name', 'Hell mode');
    await enterField(tester, 'Notes', 'Swings, heavier');
    await saveForm(tester);

    expect(find.text('Hell mode'), findsOneWidget);
    expect(find.text('Tabata 30/30 × 10'), findsOneWidget);
    expect(find.text('Swings'), findsOneWidget);
    expect(find.text('Swings, heavier'), findsOneWidget);

    await chooseFromWorkoutMenu(tester, 'Tabata 30/30 × 10', 'Edit');
    expect(fieldText(tester, 'Work'), '0:30');
    expect(fieldText(tester, 'Rest'), '0:30');
  });

  testWidgets('deleting a duplicate keeps the original', (tester) async {
    await launchApp(tester);
    await createTabata(tester, name: 'Original');
    await chooseFromWorkoutMenu(tester, 'Original', 'Duplicate');
    await enterField(tester, 'Name', 'Copy');
    await saveForm(tester);

    await chooseFromWorkoutMenu(tester, 'Copy', 'Delete');
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Copy'), findsNothing);
    expect(find.text('Original'), findsOneWidget);
  });

  testWidgets('Edit and Duplicate work for an EMOM too', (tester) async {
    await launchApp(tester);
    await createEmom(tester, minutes: 5);

    await chooseFromWorkoutMenu(tester, 'EMOM 5 min', 'Edit');
    expect(find.text('Edit EMOM'), findsOneWidget);
    expect(fieldText(tester, 'Minutes'), '5');
    await pickCount(tester, 'Minutes', '30');
    await enterField(tester, 'Notes', 'Rep ladder');
    await saveForm(tester);

    expect(find.text('EMOM 30 min'), findsOneWidget);
    expect(find.text('EMOM 5 min'), findsNothing);

    await chooseFromWorkoutMenu(tester, 'EMOM 30 min', 'Duplicate');
    expect(find.text('Duplicate EMOM'), findsOneWidget);
    expect(fieldText(tester, 'Minutes'), '30');
    expect(fieldText(tester, 'Notes'), 'Rep ladder');
    await pickCount(tester, 'Minutes', '12');
    await saveForm(tester);

    expect(find.text('EMOM 30 min'), findsOneWidget);
    expect(find.text('EMOM 12 min'), findsOneWidget);
  });

  testWidgets('tapping the row body opens the Workout without starting', (tester) async {
    await launchApp(tester);
    await createTabata(tester, name: 'Arm + core carver');

    await openWorkout(tester, 'Arm + core carver');

    expect(find.text('READY'), findsOneWidget);
    expect(find.text('START'), findsOneWidget);
    expect(find.text('GET READY'), findsNothing);
  });
}
