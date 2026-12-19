import 'package:flutter_test/flutter_test.dart';

import 'support/amrap.dart';
import 'support/harness.dart';

const tick = RecordedCue.countdownTick;
const go = RecordedCue.phaseStart;
const end = RecordedCue.end;

/// Get Ready's 3-2-1 and the start of the AMRAP.
const getReady = [tick, tick, tick, go];

void main() {
  testWidgets('after Get Ready, an AMRAP only sounds the final 3-2-1 and the '
      'end: no per-minute beeps, and taps and Undo are silent', (tester) async {
    final app = await launchApp(tester);
    await createAmrap(tester, minutes: 3);
    await startWorkout(tester, 'AMRAP 3 min');

    // Get Ready 0–5s, the AMRAP 5–185s, done at 185s.
    num now = 0;
    Future<void> expectCuesAt(num second, List<RecordedCue> expected) async {
      await elapse(tester, second - now);
      now = second;
      expect(app.cuePlayer.cues, expected, reason: 'at ${second}s');
    }

    await expectCuesAt(5, getReady);
    await expectCuesAt(40, getReady);
    await tapAnywhere(tester);
    await expectCuesAt(64.5, getReady);
    await expectCuesAt(65, getReady); // 1 minute in.
    await tapAnywhere(tester);
    await tester.tap(find.text('UNDO'));
    await tester.pump();
    await expectCuesAt(125, getReady); // 2 minutes in.
    await expectCuesAt(181.9, getReady);
    await expectCuesAt(182, [...getReady, tick]);
    await expectCuesAt(184, [...getReady, tick, tick, tick]);
    await expectCuesAt(185, [...getReady, tick, tick, tick, end]);
    expect(find.text('Total time'), findsOneWidget);

    await expectCuesAt(300, [...getReady, tick, tick, tick, end]);
  });
}
