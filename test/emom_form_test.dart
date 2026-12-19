import 'package:flutter_test/flutter_test.dart';

import 'support/emom.dart';
import 'support/harness.dart';

void main() {
  testWidgets('creating an EMOM of 12 minutes lists "EMOM 12 min"', (
    tester,
  ) async {
    await launchApp(tester);

    await createEmom(tester, minutes: 12);

    expect(find.text('EMOM 12 min'), findsOneWidget);
    expect(find.textContaining('No Workouts yet'), findsNothing);
  });

  testWidgets('an EMOM of 1 minute is valid', (tester) async {
    await launchApp(tester);

    await createEmom(tester, minutes: 1);

    expect(find.text('EMOM 1 min'), findsOneWidget);
  });

  testWidgets('the EMOM name follows the minutes until the athlete renames '
      'it, and its Notes show on the run screen', (tester) async {
    await launchApp(tester);
    await openForm(tester, 'EMOM');

    await pickCount(tester, 'Minutes', '30');
    expect(fieldText(tester, 'Name'), 'EMOM 30 min');

    await enterField(tester, 'Name', 'Rep ladder');
    await pickCount(tester, 'Minutes', '20');
    expect(fieldText(tester, 'Name'), 'Rep ladder');

    await enterField(tester, 'Notes', '15 swings');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Rep ladder'), findsOneWidget);

    await startWorkout(tester, 'Rep ladder');
    expect(onRunScreen(find.text('15 swings')), findsOneWidget);
  });

  testWidgets('the EMOM Minutes wheel offers 1 to 99', (tester) async {
    await launchApp(tester);
    await openForm(tester, 'EMOM');

    await openWheels(tester, 'Minutes');

    expect(wheelItems(tester, 'count'), [for (var m = 1; m <= 99; m++) '$m']);
  });
}
