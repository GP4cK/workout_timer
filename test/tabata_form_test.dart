import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  testWidgets('creating a Tabata with the defaults lists "Tabata 20/10 × 8"', (
    tester,
  ) async {
    await launchApp(tester);

    await createTabata(tester);

    expect(find.text('Tabata 20/10 × 8'), findsOneWidget);
    expect(find.textContaining('No Workouts yet'), findsNothing);
  });

  testWidgets('the Tabata form shows the total time, with no final rest', (
    tester,
  ) async {
    await launchApp(tester);
    await openForm(tester, 'Tabata');

    // Defaults 20/10 × 8: 8 × 20s work + 7 × 10s rest.
    expect(find.text('Total time 3:50'), findsOneWidget);

    await pickSeconds(tester, 'Work', 30);
    await pickSeconds(tester, 'Rest', 30);
    await pickCount(tester, 'Rounds', '10');

    expect(find.text('Total time 9:30'), findsOneWidget);
  });

  testWidgets('a non-default Tabata is listed under its automatic name', (
    tester,
  ) async {
    await launchApp(tester);

    await createTabata(tester, workSeconds: 40, restSeconds: 20, rounds: 10);

    expect(find.text('Tabata 40/20 × 10'), findsOneWidget);
  });

  testWidgets('seconds wheels go in 5s steps, from 0:05 to 10:00', (
    tester,
  ) async {
    await launchApp(tester);
    await openForm(tester, 'Tabata');
    await openWheels(tester, 'Work');

    expect(wheelItems(tester, 'minutes'), [for (var m = 0; m <= 10; m++) '$m']);
    expect(wheelItems(tester, 'seconds'), [
      for (var s = 0; s < 60; s += 5) s.toString().padLeft(2, '0'),
    ]);
    expect(wheelItem(tester, 'minutes'), '0');
    expect(wheelItem(tester, 'seconds'), '20');

    // 0:00 turns back to 0:05.
    await spinWheel(tester, 'seconds', '00');
    expect(wheelItem(tester, 'seconds'), '05');

    // Past 10:00 turns back to 10:00.
    await spinWheel(tester, 'seconds', '30');
    await spinWheel(tester, 'minutes', '10');
    expect(wheelItem(tester, 'seconds'), '00');

    await tapDone(tester);
    expect(fieldText(tester, 'Work'), '10:00');
  });

  testWidgets('dismissing the wheels keeps the value', (tester) async {
    await launchApp(tester);
    await openForm(tester, 'Tabata');
    await openWheels(tester, 'Rest');

    await spinWheel(tester, 'seconds', '45');
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(fieldText(tester, 'Rest'), '0:10');
    expect(fieldText(tester, 'Name'), 'Tabata 20/10 × 8');
  });

  testWidgets('the smallest Tabata is 5s work, 5s rest and 1 Round', (
    tester,
  ) async {
    await launchApp(tester);

    await createTabata(tester, workSeconds: 5, restSeconds: 5, rounds: 1);

    expect(find.text('Tabata 5/5 × 1'), findsOneWidget);
  });
}
