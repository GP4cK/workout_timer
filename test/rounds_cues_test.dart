import 'package:flutter_test/flutter_test.dart';

import 'support/cues.dart';
import 'support/harness.dart';
import 'support/rounds.dart';

void main() {
  testWidgets('Rounds sound each work and rest start, 3-2-1 before the end of '
      'each rest but none before the athlete ends the work, and end on the '
      'target Round\'s tap', (tester) async {
    final app = await launchApp(tester);
    await createRounds(tester, restSeconds: 5, targetRounds: 2);
    await startWorkout(tester, 'Rounds × 2 · 5s rest');

    num now = 0;
    Future<void> expectCuesAt(num second, List<RecordedCue> expected) async {
      await elapse(tester, second - now);
      now = second;
      expect(app.cuePlayer.cues, expected, reason: 'at ${second}s');
    }

    await expectCuesAt(5, [go]);
    // Untimed work: no countdown, however long it takes.
    await expectCuesAt(15, [go]);
    await tapAnywhere(tester);
    expect(app.cuePlayer.cues, [go, go], reason: 'rest starts');
    await expectCuesAt(16.9, [go, go]);
    await expectCuesAt(17, [go, go, tick]);
    await expectCuesAt(19, [go, go, tick, tick, tick]);
    await expectCuesAt(20, [go, go, tick, tick, tick, go]);
    await expectCuesAt(40, [go, go, tick, tick, tick, go]);

    await tapAnywhere(tester);
    expect(find.text('Total time'), findsOneWidget);
    const all = [go, go, tick, tick, tick, go, end];
    expect(app.cuePlayer.cues, all);

    await expectCuesAt(100, all);
  });

  testWidgets('Undo is silent and cancels the rest\'s countdown, Skip rest '
      'sounds the next work start, and Finish sounds the end', (tester) async {
    final app = await launchApp(tester);
    await createRounds(tester, restSeconds: 5);
    await startWorkout(tester, 'Rounds · 5s rest');

    num now = 0;
    Future<void> expectCuesAt(num second, List<RecordedCue> expected) async {
      await elapse(tester, second - now);
      now = second;
      expect(app.cuePlayer.cues, expected, reason: 'at ${second}s');
    }

    await expectCuesAt(10, [go]);
    await tapAnywhere(tester);
    await expectCuesAt(11.5, [go, go]);
    await tester.tap(find.text('UNDO'));
    await tester.pump();
    // The rest would have ticked at 12, 13 and 14s and ended at 15s.
    await expectCuesAt(30, [go, go]);

    await tapAnywhere(tester);
    await expectCuesAt(31, [go, go, go]);
    await tester.tap(find.text('SKIP REST'));
    await tester.pump();
    expect(app.cuePlayer.cues, [go, go, go, go]);
    // Nothing of the skipped rest's countdown.
    await expectCuesAt(50, [go, go, go, go]);

    await tester.tap(find.text('FINISH'));
    await tester.pump();
    expect(find.text('Total time'), findsOneWidget);
    expect(app.cuePlayer.cues, [go, go, go, go, end]);

    await expectCuesAt(100, [go, go, go, go, end]);
  });
}
