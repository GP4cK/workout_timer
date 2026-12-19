import 'package:flutter_test/flutter_test.dart';

import 'support/amrap.dart';
import 'support/cues.dart';
import 'support/harness.dart';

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

    await expectCuesAt(5, [go]);
    await expectCuesAt(40, [go]);
    await tapAnywhere(tester);
    await expectCuesAt(64.5, [go]);
    await expectCuesAt(65, [go]); // 1 minute in.
    await tapAnywhere(tester);
    await tester.tap(find.text('UNDO'));
    await tester.pump();
    await expectCuesAt(125, [go]); // 2 minutes in.
    await expectCuesAt(181.9, [go]);
    await expectCuesAt(182, [go, tick]);
    await expectCuesAt(184, [go, tick, tick, tick]);
    await expectCuesAt(185, [go, tick, tick, tick, end]);
    expect(find.text('Total time'), findsOneWidget);

    await expectCuesAt(300, [go, tick, tick, tick, end]);
  });
}
