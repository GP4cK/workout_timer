import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/app.dart';
import 'package:workout_timer/cues/cue_player.dart';
import 'package:workout_timer/form/wheel_field.dart';
import 'package:workout_timer/home/workout_card.dart';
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

/// Records whether the run has asked to keep the screen awake.
class FakeRunKeepAlive implements RunKeepAlive {
  bool isActive = false;

  @override
  Future<void> start() async {
    isActive = true;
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
        keepAlive: keepAlive,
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
  await openForm(tester, 'Tabata');
  if (name != null) await enterField(tester, 'Name', name);
  if (notes != null) await enterField(tester, 'Notes', notes);
  if (workSeconds != null) await pickSeconds(tester, 'Work', workSeconds);
  if (restSeconds != null) await pickSeconds(tester, 'Rest', restSeconds);
  if (rounds != null) await pickCount(tester, 'Rounds', '$rounds');
  await saveForm(tester);
}

/// Opens the form for a new Workout of [workoutType] (EMOM, Tabata, Rounds
/// or AMRAP) from Home.
Future<void> openForm(WidgetTester tester, String workoutType) async {
  await tester.tap(find.byTooltip('New Workout'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(workoutType));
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
  await pickSeconds(tester, 'Get Ready', seconds);
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

Future<void> enterField(WidgetTester tester, String label, String text) async {
  await tester.enterText(find.widgetWithText(TextFormField, label), text);
  await tester.pump();
}

/// The text currently in the form field labelled [label]: what was typed,
/// or the value shown by a wheel field.
String fieldText(WidgetTester tester, String label) {
  final picker = find.widgetWithText(PickerField, label);
  if (picker.evaluate().isNotEmpty) {
    return tester
        .widget<Text>(
          find.descendant(
            of: picker,
            matching: find.byKey(PickerField.valueKey),
          ),
        )
        .data!;
  }
  return tester
      .widget<EditableText>(
        find.descendant(
          of: find.widgetWithText(TextFormField, label),
          matching: find.byType(EditableText),
        ),
      )
      .controller
      .text;
}

/// Taps the wheel field labelled [label] to open its wheels.
Future<void> openWheels(WidgetTester tester, String label) async {
  final field = find.widgetWithText(PickerField, label);
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.tap(field);
  await tester.pumpAndSettle();
}

/// Turns the open [wheel] (minutes, seconds or count) to [item], then lets
/// it come to rest.
Future<void> spinWheel(WidgetTester tester, String wheel, String item) async {
  final w = tester.widget<Wheel>(find.byKey(Key('$wheel-wheel')));
  final index = w.items.indexOf(item);
  expect(index, isNot(-1), reason: '"$item" is on the $wheel wheel');
  w.controller.jumpToItem(index);
  await tester.pumpAndSettle();
}

/// The item the open [wheel] is resting on.
String wheelItem(WidgetTester tester, String wheel) {
  final w = tester.widget<Wheel>(find.byKey(Key('$wheel-wheel')));
  return w.items[w.controller.selectedItem];
}

/// The items of the open [wheel], in order.
List<String> wheelItems(WidgetTester tester, String wheel) =>
    tester.widget<Wheel>(find.byKey(Key('$wheel-wheel'))).items;

/// Closes the open wheels with Done.
Future<void> tapDone(WidgetTester tester) async {
  await tester.tap(find.text('Done'));
  await tester.pumpAndSettle();
}

/// Picks [seconds] (a multiple of 5) on the minutes and seconds wheels of the
/// field labelled [label].
Future<void> pickSeconds(WidgetTester tester, String label, int seconds) async {
  await openWheels(tester, label);
  await spinWheel(tester, 'minutes', '${seconds ~/ 60}');
  await spinWheel(tester, 'seconds', (seconds % 60).toString().padLeft(2, '0'));
  await tapDone(tester);
}

/// Picks [item] (a number, or e.g. "Open-ended") on the wheel of the field
/// labelled [label].
Future<void> pickCount(WidgetTester tester, String label, String item) async {
  await openWheels(tester, label);
  await spinWheel(tester, 'count', item);
  await tapDone(tester);
}

/// Opens a Workout on Home and waits for the route transition to finish.
Future<void> openWorkout(WidgetTester tester, String name) async {
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
}

/// Starts an already open Workout at the current fake instant.
Future<void> pressStart(WidgetTester tester) async {
  await tester.tap(onRunScreen(find.text('START')));
  await tester.pump();
}

/// Opens a Workout and explicitly starts it.
Future<void> startWorkout(WidgetTester tester, String name) async {
  await openWorkout(tester, name);
  await pressStart(tester);
}

/// Opens the ⋮ menu of the Workout named [name] on Home.
Future<void> openWorkoutMenu(WidgetTester tester, String name) async {
  await tester.tap(
    find.descendant(
      of: find.widgetWithText(WorkoutCard, name),
      matching: find.byTooltip('More'),
    ),
  );
  await tester.pumpAndSettle();
}

/// Picks [action] (Edit, Duplicate or Delete) from the ⋮ menu of the Workout
/// named [name] on Home.
Future<void> chooseFromWorkoutMenu(
  WidgetTester tester,
  String name,
  String action,
) async {
  await openWorkoutMenu(tester, name);
  await tester.tap(find.text(action));
  await tester.pumpAndSettle();
}

/// Scrolls the Workout form to its Save button and taps it.
Future<void> saveForm(WidgetTester tester) async {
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

/// Advances fake time by [seconds] (may be fractional).
Future<void> elapse(WidgetTester tester, num seconds) =>
    tester.pump(Duration(milliseconds: (seconds * 1000).round()));

/// Finds [finder] on the run screen only (Home may still be on screen while
/// the run screen's route transition plays).
Finder onRunScreen(Finder finder) =>
    find.descendant(of: find.byKey(const Key('run-screen')), matching: finder);

/// Taps the run screen above the action band, off-centre, as a knuckle might.
Future<void> tapAnywhere(WidgetTester tester) async {
  await tester.tapAt(
    tester.getTopRight(find.byKey(const Key('tap-target'))) +
        const Offset(-30, 200),
  );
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

/// The colour the run screen draws [text] in.
Color? runScreenTextColour(WidgetTester tester, String text) =>
    tester.widget<Text>(onRunScreen(find.text(text))).style?.color;

const tigerFlame = Color(0xFFFF621F);
const yellow = Color(0xFFFFF903);
const azureBlue = Color(0xFF037CFE);
