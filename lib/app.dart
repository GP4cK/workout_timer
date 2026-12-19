import 'package:clock/clock.dart';
import 'package:flutter/material.dart';

import 'cues/cue_player.dart';
import 'home/home_screen.dart';
import 'workout/workout_store.dart';

/// The app, built from its injectable dependencies so tests can swap in fake
/// time, an in-memory Workout Store and a recording Cue Player.
class WorkoutTimerApp extends StatelessWidget {
  const WorkoutTimerApp({
    super.key,
    required this.clock,
    required this.store,
    required this.cuePlayer,
  });

  final Clock clock;
  final WorkoutStore store;
  final CuePlayer cuePlayer;

  @override
  Widget build(BuildContext context) {
    return AppServices(
      clock: clock,
      store: store,
      cuePlayer: cuePlayer,
      child: MaterialApp(
        title: 'Workout Timer',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF621F)),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}

/// Gives every screen access to the app's injected dependencies.
class AppServices extends InheritedWidget {
  const AppServices({
    super.key,
    required this.clock,
    required this.store,
    required this.cuePlayer,
    required super.child,
  });

  final Clock clock;
  final WorkoutStore store;
  final CuePlayer cuePlayer;

  static AppServices of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppServices>()!;

  @override
  bool updateShouldNotify(AppServices oldWidget) =>
      clock != oldWidget.clock ||
      store != oldWidget.store ||
      cuePlayer != oldWidget.cuePlayer;
}
