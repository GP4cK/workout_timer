import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/amrap.dart';
import 'support/emom.dart';
import 'support/harness.dart';
import 'support/rounds.dart';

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
  testWidgets('each Workout card leads with its Workout Type and total time, '
      'and spells out its parameters', (tester) async {
    await launchApp(tester);
    await createTabata(tester);
    await createEmom(tester, minutes: 12);
    await createAmrap(tester, minutes: 20);

    expect(find.text('TABATA'), findsOneWidget);
    expect(find.text('3:50'), findsOneWidget);
    expect(find.text('20s work · 10s rest · 8 Rounds'), findsOneWidget);

    expect(find.text('EMOM'), findsOneWidget);
    expect(find.text('12:00'), findsOneWidget);
    expect(find.text('12 × 1 min'), findsOneWidget);

    expect(find.text('AMRAP'), findsOneWidget);
    expect(find.text('20:00'), findsOneWidget);
    expect(find.text('As many Rounds as possible'), findsOneWidget);
  });

  testWidgets('a Rounds card shows its target and rest, and no total time '
      'since the athlete sets the pace', (tester) async {
    await launchApp(tester);
    await createRounds(tester, restSeconds: 90, targetRounds: 5);
    await createRounds(tester, restSeconds: 60);

    expect(find.text('ROUNDS'), findsNWidgets(2));
    expect(find.text('5 Rounds · 90s rest'), findsOneWidget);
    expect(find.text('Open-ended · 60s rest'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^\d+:\d\d$')), findsNothing);
  });

  testWidgets('a Workout card shows the start of its Notes', (tester) async {
    await launchApp(tester);
    await createTabata(tester, name: 'Burpees', notes: 'Burpees / squats');

    expect(find.text('Burpees / squats'), findsOneWidget);
  });

  testWidgets('the Open Workout button on a card opens it without starting', (tester) async {
    await launchApp(tester);
    await createTabata(tester, name: 'Arm + core carver');

    await tester.tap(find.byTooltip('Open Workout'));
    await tester.pumpAndSettle();

    expect(find.text('READY'), findsOneWidget);
    expect(find.text('START'), findsOneWidget);
    expect(find.text('GET READY'), findsNothing);
  });
}
