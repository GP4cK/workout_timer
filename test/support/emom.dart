import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

/// Creates an EMOM through the UI: + → EMOM → fill the form → Save.
Future<void> createEmom(WidgetTester tester, {required int minutes}) async {
  await openForm(tester, 'EMOM');
  await enterField(tester, 'Minutes', '$minutes');
  await saveForm(tester);
}
