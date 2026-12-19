import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

/// Creates an AMRAP through the UI: + → AMRAP → fill the form → Save.
/// Fields left null keep the form's defaults.
Future<void> createAmrap(
  WidgetTester tester, {
  int? minutes,
  String? name,
  String? notes,
}) async {
  await openForm(tester, 'AMRAP');
  if (name != null) await enterField(tester, 'Name', name);
  if (notes != null) await enterField(tester, 'Notes', notes);
  if (minutes != null) await enterField(tester, 'Duration (min)', '$minutes');
  await saveForm(tester);
}
