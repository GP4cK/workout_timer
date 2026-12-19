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
}
