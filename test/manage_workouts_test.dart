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

  testWidgets('tapping the row body still starts the Workout', (tester) async {
    await launchApp(tester);
    await createTabata(tester, name: 'Arm + core carver');

    await startWorkout(tester, 'Arm + core carver');

    expect(find.text('GET READY'), findsOneWidget);
  });
}
