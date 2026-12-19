import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/app.dart';
import 'package:workout_timer/cues/cue_player.dart';
import 'package:workout_timer/run/run_keep_alive.dart';
import 'package:workout_timer/workout/in_memory_workout_store.dart';
import 'package:workout_timer/workout/workout_store.dart';

enum RecordedCue { countdownTick, phaseStart, end }

/// Records every cue the app asks for, in order.
class RecordingCuePlayer implements CuePlayer {
  final List<RecordedCue> cues = [];

  @override
  void countdownTick() => cues.add(RecordedCue.countdownTick);

  @override
  void phaseStart() => cues.add(RecordedCue.phaseStart);

  @override
  void end() => cues.add(RecordedCue.end);
}

/// Stands in for the platform keep-alive: remembers whether a run is
/// currently being kept alive, and for which Workout.
class FakeRunKeepAlive implements RunKeepAlive {
  bool isActive = false;
  String? workoutName;

  @override
  Future<void> start({required String workoutName}) async {
    isActive = true;
    this.workoutName = workoutName;
  }

  @override
  Future<void> stop() async {
    isActive = false;
  }
}

/// The app wired with the test fakes: the test binding's fake time
/// (advanced with `tester.pump(duration)`), an in-memory Workout Store and a
/// recording Cue Player and a fake Run keep-alive.
class TestApp {
  TestApp({
    WorkoutStore? store,
    RecordingCuePlayer? cuePlayer,
    FakeRunKeepAlive? keepAlive,
  }) : store = store ?? InMemoryWorkoutStore(),
       cuePlayer = cuePlayer ?? RecordingCuePlayer(),
       keepAlive = keepAlive ?? FakeRunKeepAlive();

  final WorkoutStore store;
  final RecordingCuePlayer cuePlayer;
  final FakeRunKeepAlive keepAlive;

  Future<void> pump(WidgetTester tester) async {
    // A portrait phone screen (the app is portrait only).
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WorkoutTimerApp(
        // Inside a widget test, the zone clock is the binding's fake clock.
        clock: clock,
        store: store,
        cuePlayer: cuePlayer,
        keepAlive: keepAlive,
      ),
    );
    await tester.pump();
  }
}

/// Launches the app with fresh fakes.
Future<TestApp> launchApp(WidgetTester tester) async {
  final app = TestApp();
  await app.pump(tester);
  return app;
}

/// Creates a Tabata through the UI: + → Tabata → fill the form → Save.
/// Fields left null keep the form's defaults.
Future<void> createTabata(
  WidgetTester tester, {
  int? workSeconds,
  int? restSeconds,
  int? rounds,
}) async {
  await openTabataForm(tester);
  if (workSeconds != null) await enterField(tester, 'Work (s)', '$workSeconds');
  if (restSeconds != null) await enterField(tester, 'Rest (s)', '$restSeconds');
  if (rounds != null) await enterField(tester, 'Rounds', '$rounds');
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

Future<void> openTabataForm(WidgetTester tester) async {
  await tester.tap(find.byTooltip('New Workout'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Tabata'));
  await tester.pumpAndSettle();
}

Future<void> enterField(WidgetTester tester, String label, String text) async {
  await tester.enterText(find.widgetWithText(TextFormField, label), text);
  await tester.pump();
}

/// Taps a Workout on Home to start it. The run starts at the current fake
/// instant; the route transition does not delay it.
Future<void> startWorkout(WidgetTester tester, String name) async {
  await tester.tap(find.text(name));
  await tester.pump();
  // The pushed route is offstage for its first frame (Hero measurement);
  // a second frame at the same instant puts it on screen.
  await tester.pump();
}

/// Advances fake time by [seconds] (may be fractional).
Future<void> elapse(WidgetTester tester, num seconds) =>
    tester.pump(Duration(milliseconds: (seconds * 1000).round()));

/// The full-screen phase colour currently shown on the run screen.
Color runScreenColour(WidgetTester tester) => tester
    .widget<Scaffold>(find.byKey(const Key('run-screen')))
    .backgroundColor!;

const tigerFlame = Color(0xFFFF621F);
const yellow = Color(0xFFFFF903);
const azureBlue = Color(0xFF037CFE);
