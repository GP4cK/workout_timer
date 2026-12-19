import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

/// Creates a Rounds Workout through the UI: + → Rounds → fill the form →
/// Save. Fields left null keep the form's defaults (no target).
Future<void> createRounds(
  WidgetTester tester, {
  int? restSeconds,
  int? targetRounds,
  String? name,
  String? notes,
}) async {
  await openRoundsForm(tester);
  if (name != null) await enterField(tester, 'Name', name);
  if (notes != null) await enterField(tester, 'Notes', notes);
  if (restSeconds != null) await enterField(tester, 'Rest (s)', '$restSeconds');
  if (targetRounds != null) {
    await enterField(tester, 'Target Rounds (optional)', '$targetRounds');
  }
  await saveForm(tester);
}

Future<void> openRoundsForm(WidgetTester tester) async {
  await tester.tap(find.byTooltip('New Workout'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Rounds'));
  await tester.pumpAndSettle();
}
