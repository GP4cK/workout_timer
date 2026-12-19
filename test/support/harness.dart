import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/app.dart';
import 'package:workout_timer/cues/cue_player.dart';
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

/// The app wired with the three test fakes: the test binding's fake time
/// (advanced with `tester.pump(duration)`), an in-memory Workout Store and a
/// recording Cue Player.
class TestApp {
  TestApp({WorkoutStore? store, RecordingCuePlayer? cuePlayer})
    : store = store ?? InMemoryWorkoutStore(),
      cuePlayer = cuePlayer ?? RecordingCuePlayer();

  final WorkoutStore store;
  final RecordingCuePlayer cuePlayer;

  Future<void> pump(WidgetTester tester, {Size screen = phoneScreen}) async {
    // A portrait phone screen (the app is portrait only).
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = screen * 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WorkoutTimerApp(
        // Inside a widget test, the zone clock is the binding's fake clock.
        clock: clock,
        store: store,
        cuePlayer: cuePlayer,
      ),
    );
    await tester.pump();
  }
}

/// A typical portrait phone, in logical pixels.
const phoneScreen = Size(360, 780);

/// A small portrait phone, in logical pixels.
const smallPhoneScreen = Size(360, 640);

/// Launches the app with fresh fakes on a [screen] of the given logical size.
Future<TestApp> launchApp(
  WidgetTester tester, {
  Size screen = phoneScreen,
}) async {
  final app = TestApp();
  await app.pump(tester, screen: screen);
  return app;
}

/// Creates a Tabata through the UI: + → Tabata → fill the form → Save.
/// Fields left null keep the form's defaults.
Future<void> createTabata(
  WidgetTester tester, {
  int? workSeconds,
  int? restSeconds,
  int? rounds,
  String? name,
  String? notes,
}) async {
  await openTabataForm(tester);
  if (name != null) await enterField(tester, 'Name', name);
  if (notes != null) await enterField(tester, 'Notes', notes);
  if (workSeconds != null) await enterField(tester, 'Work (s)', '$workSeconds');
  if (restSeconds != null) await enterField(tester, 'Rest (s)', '$restSeconds');
  if (rounds != null) await enterField(tester, 'Rounds', '$rounds');
  await tester.scrollUntilVisible(
    find.text('Save'),
    200,
    scrollable: find
        .descendant(of: find.byType(Form), matching: find.byType(Scrollable))
        .first,
  );
  await tester.ensureVisible(find.text('Save'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

Future<void> openTabataForm(WidgetTester tester) async {
  await tester.tap(find.byTooltip('New Workout'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Tabata'));
  await tester.pumpAndSettle();
}

/// Creates a Rounds Workout through the UI: + → Rounds → fill the form →
/// Save. Fields left null keep the form's defaults (no target).
Future<void> createRounds(
  WidgetTester tester, {
  int? restSeconds,
  int? targetRounds,
  String? name,
  String? notes,
}) async {
  await openRoundsForm(tester);
  if (name != null) await enterField(tester, 'Name', name);
  if (notes != null) await enterField(tester, 'Notes', notes);
  if (restSeconds != null) await enterField(tester, 'Rest (s)', '$restSeconds');
  if (targetRounds != null) {
    await enterField(tester, 'Target Rounds (optional)', '$targetRounds');
  }
  await tapSave(tester);
}

Future<void> openRoundsForm(WidgetTester tester) async {
  await tester.tap(find.byTooltip('New Workout'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Rounds'));
  await tester.pumpAndSettle();
}

/// Scrolls the Workout form to its Save button and taps it.
Future<void> tapSave(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('Save'),
    200,
    scrollable: find
        .descendant(of: find.byType(Form), matching: find.byType(Scrollable))
        .first,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

/// Opens the app settings from Home.
Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
}

/// Sets the Get Ready duration through the settings screen, then returns Home.
Future<void> setGetReady(WidgetTester tester, int seconds) async {
  await openSettings(tester);
  await enterField(tester, 'Get Ready (s)', '$seconds');
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

Future<void> enterField(WidgetTester tester, String label, String text) async {
  await tester.enterText(find.widgetWithText(TextFormField, label), text);
  await tester.pump();
}

/// The text currently in the form field labelled [label].
String fieldText(WidgetTester tester, String label) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.widgetWithText(TextFormField, label),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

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

/// Finds [finder] on the run screen only (Home may still be on screen while
/// the run screen's route transition plays).
Finder onRunScreen(Finder finder) =>
    find.descendant(of: find.byKey(const Key('run-screen')), matching: finder);

/// Taps the middle of the run screen, as an athlete hitting it with a
/// knuckle would.
Future<void> tapAnywhere(WidgetTester tester) async {
  await tester.tapAt(tester.getCenter(find.byKey(const Key('run-screen'))));
  await tester.pump();
}

/// Expects the run screen's counter to show Round [round] of [of].
void expectRound(int round, {required int of}) {
  expect(find.text('ROUND'), findsOneWidget);
  expect(find.text('$round'), findsOneWidget);
  expect(find.text('of $of'), findsOneWidget);
}

/// The full-screen phase colour currently shown on the run screen.
Color runScreenColour(WidgetTester tester) => tester
    .widget<Scaffold>(find.byKey(const Key('run-screen')))
    .backgroundColor!;

const tigerFlame = Color(0xFFFF621F);
const yellow = Color(0xFFFFF903);
const azureBlue = Color(0xFF037CFE);
