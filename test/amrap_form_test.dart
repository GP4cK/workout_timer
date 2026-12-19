import 'package:flutter_test/flutter_test.dart';

import 'support/amrap.dart';
import 'support/harness.dart';

void main() {
  testWidgets('creating an AMRAP with the default duration lists '
      '"AMRAP 30 min"', (tester) async {
    await launchApp(tester);

    await createAmrap(tester);

    expect(find.text('AMRAP 30 min'), findsOneWidget);
    expect(find.textContaining('No Workouts yet'), findsNothing);
  });

  testWidgets('an AMRAP is listed under its automatic name', (tester) async {
    await launchApp(tester);

    await createAmrap(tester, minutes: 12);

    expect(find.text('AMRAP 12 min'), findsOneWidget);
  });

  testWidgets('the AMRAP name follows the duration until the athlete renames '
      'it, and Notes are saved', (tester) async {
    await launchApp(tester);
    await openForm(tester, 'AMRAP');

    expect(fieldText(tester, 'Name'), 'AMRAP 30 min');
    await pickCount(tester, 'Duration', '20');
    expect(fieldText(tester, 'Name'), 'AMRAP 20 min');

    await enterField(tester, 'Name', 'Kettlebell carver');
    await pickCount(tester, 'Duration', '25');
    expect(fieldText(tester, 'Name'), 'Kettlebell carver');

    await enterField(tester, 'Notes', 'Swings / presses');
    await saveForm(tester);

    expect(find.text('Kettlebell carver'), findsOneWidget);
    expect(find.text('Swings / presses'), findsOneWidget);
  });

  testWidgets('the AMRAP Duration wheel offers 1 to 60 min', (tester) async {
    await launchApp(tester);
    await openForm(tester, 'AMRAP');

    await openWheels(tester, 'Duration');

    expect(wheelItems(tester, 'count'), [for (var m = 1; m <= 60; m++) '$m']);
    expect(wheelItem(tester, 'count'), '30');
  });

  testWidgets('Edit and Duplicate work for an AMRAP', (tester) async {
    await launchApp(tester);
    await createAmrap(tester, minutes: 20);

    await chooseFromWorkoutMenu(tester, 'AMRAP 20 min', 'Edit');
    expect(find.text('Edit AMRAP'), findsOneWidget);
    expect(fieldText(tester, 'Duration'), '20 min');
    await pickCount(tester, 'Duration', '30');
    await enterField(tester, 'Notes', 'Swings / presses');
    await saveForm(tester);

    expect(find.text('AMRAP 30 min'), findsOneWidget);
    expect(find.text('AMRAP 20 min'), findsNothing);

    await chooseFromWorkoutMenu(tester, 'AMRAP 30 min', 'Duplicate');
    expect(find.text('Duplicate AMRAP'), findsOneWidget);
    expect(fieldText(tester, 'Duration'), '30 min');
    expect(fieldText(tester, 'Notes'), 'Swings / presses');
    await pickCount(tester, 'Duration', '12');
    await saveForm(tester);

    expect(find.text('AMRAP 30 min'), findsOneWidget);
    expect(find.text('AMRAP 12 min'), findsOneWidget);
  });
}
