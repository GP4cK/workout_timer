import 'package:clock/clock.dart';
import 'package:flutter/material.dart';

import 'cues/cue_player.dart';
import 'home/home_screen.dart';
import 'run/run_keep_alive.dart';
import 'workout/workout_store.dart';

/// The app, built from its injectable dependencies so tests can swap in fake
/// time, an in-memory Workout Store, a recording Cue Player and a fake Run
/// keep-alive.
class WorkoutTimerApp extends StatelessWidget {
  const WorkoutTimerApp({
    super.key,
    required this.clock,
    required this.store,
    required this.cuePlayer,
    required this.keepAlive,
  });

  final Clock clock;
  final WorkoutStore store;
  final CuePlayer cuePlayer;
  final RunKeepAlive keepAlive;

  @override
  Widget build(BuildContext context) {
    return AppServices(
      clock: clock,
      store: store,
      cuePlayer: cuePlayer,
      keepAlive: keepAlive,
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
    required this.keepAlive,
    required super.child,
  });

  final Clock clock;
  final WorkoutStore store;
  final CuePlayer cuePlayer;
  final RunKeepAlive keepAlive;

  static AppServices of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppServices>()!;

  @override
  bool updateShouldNotify(AppServices oldWidget) =>
      clock != oldWidget.clock ||
      store != oldWidget.store ||
      cuePlayer != oldWidget.cuePlayer ||
      keepAlive != oldWidget.keepAlive;
}
