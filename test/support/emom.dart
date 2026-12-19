import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

/// Creates an EMOM through the UI: + → EMOM → fill the form → Save.
Future<void> createEmom(WidgetTester tester, {required int minutes}) async {
  await openEmomForm(tester);
  await enterField(tester, 'Minutes', '$minutes');
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

Future<void> openEmomForm(WidgetTester tester) async {
  await tester.tap(find.byTooltip('New Workout'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('EMOM'));
  await tester.pumpAndSettle();
}
