import 'package:flutter_test/flutter_test.dart';

import 'support/cues.dart';
import 'support/emom.dart';
import 'support/harness.dart';

void main() {
  testWidgets('an EMOM 2 ticks 3-2-1 before each minute boundary and the end, '
      'sounds each new minute and ends with one end cue', (tester) async {
    final app = await launchApp(tester);
    await createEmom(tester, minutes: 2);
    await startWorkout(tester, 'EMOM 2 min');

    // Get Ready 0–5s, minute 1 5–65s, minute 2 65–125s, done at 125s.
    num now = 0;
    Future<void> expectCuesAt(num second, List<RecordedCue> expected) async {
      await elapse(tester, second - now);
      now = second;
      expect(app.cuePlayer.cues, expected, reason: 'at ${second}s');
    }

    await expectCuesAt(5, [go]);
    // Nothing during the minute until its last 3 seconds.
    await expectCuesAt(61.9, [go]);
    await expectCuesAt(62, [go, tick]);
    await expectCuesAt(64, [go, tick, tick, tick]);
    await expectCuesAt(65, [go, tick, tick, tick, go]);
    await expectCuesAt(121.9, [go, tick, tick, tick, go]);
    await expectCuesAt(124, [
      go,
      ...[tick, tick, tick, go],
      ...[tick, tick, tick],
    ]);
    await expectCuesAt(125, [
      go,
      ...[tick, tick, tick, go],
      ...[tick, tick, tick, end],
    ]);
    expect(find.text('Total time'), findsOneWidget);

    // Nothing more once done.
    await expectCuesAt(300, [
      go,
      ...[tick, tick, tick, go],
      ...[tick, tick, tick, end],
    ]);
  });
}
