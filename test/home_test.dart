import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  testWidgets('Home shows an empty-state hint pointing at + when there are no '
      'Workouts', (tester) async {
    await launchApp(tester);

    expect(find.textContaining('No Workouts yet'), findsOneWidget);
    expect(find.textContaining('+'), findsOneWidget);
    expect(find.byTooltip('New Workout'), findsOneWidget);
  });

  testWidgets('+ offers the Workout Types in a bottom sheet over Home, and '
      'dismissing it leaves Home as it was', (tester) async {
    await launchApp(tester);

    await tester.tap(find.byTooltip('New Workout'));
    await tester.pumpAndSettle();

    final sheet = find.byType(BottomSheet);
    expect(sheet, findsOneWidget);
    for (final type in ['EMOM', 'Tabata', 'Rounds', 'AMRAP']) {
      expect(
        find.descendant(of: sheet, matching: find.text(type)),
        findsOneWidget,
      );
    }
    expect(find.textContaining('No Workouts yet'), findsOneWidget);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(sheet, findsNothing);
    expect(find.textContaining('No Workouts yet'), findsOneWidget);
  });

  testWidgets('backing out of a new Workout form returns to Home without '
      'saving', (tester) async {
    await launchApp(tester);
    await openForm(tester, 'Tabata');

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.textContaining('No Workouts yet'), findsOneWidget);
  });
}
