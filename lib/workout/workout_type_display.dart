import 'package:flutter/material.dart';

import '../palette.dart';
import 'workout.dart';

/// How the app presents a Workout Type: what to call it, and how its run and
/// end screens read. Adding a Workout Type means adding one entry here.
class WorkoutTypeDisplay {
  const WorkoutTypeDisplay._({
    required this.label,
    required this.description,
    required this.counterLabel,
    required this.colour,
    required this.icon,
    this.counterShowsRoundsDone = false,
    this.tapHint,
    this.listsRoundTimes = false,
  });

  static WorkoutTypeDisplay of(WorkoutParams params) => switch (params) {
    EmomParams() => _emom,
    TabataParams() => _tabata,
    RoundsParams() => _rounds,
    AmrapParams() => _amrap,
  };

  static const _emom = WorkoutTypeDisplay._(
    label: 'EMOM',
    colour: aquamarine,
    icon: Icons.av_timer,
    description: 'A new Round every minute',
    // An EMOM Round is a minute.
    counterLabel: 'MINUTE',
  );

  static const _tabata = WorkoutTypeDisplay._(
    label: 'Tabata',
    colour: tigerFlame,
    icon: Icons.swap_horiz,
    description: 'Work and rest alternating',
    counterLabel: 'ROUND',
  );

  static const _rounds = WorkoutTypeDisplay._(
    label: 'Rounds',
    colour: slimeLime,
    icon: Icons.loop,
    description: 'Untimed work, then a timed rest',
    counterLabel: 'ROUND',
    tapHint: 'TAP ANYWHERE WHEN ROUND IS DONE',
    listsRoundTimes: true,
  );

  static const _amrap = WorkoutTypeDisplay._(
    label: 'AMRAP',
    colour: azureBlue,
    icon: Icons.all_inclusive,
    description: 'As many Rounds as possible in a set time',
    counterLabel: 'ROUNDS DONE',
    counterShowsRoundsDone: true,
    tapHint: 'TAP ANYWHERE TO COUNT A ROUND',
  );

  /// The Workout Type's name, e.g. on the type picker and form titles.
  final String label;

  /// Marks the Workout Type's Workouts on Home.
  final Color colour;
  final IconData icon;

  /// One line on the type picker saying how the Workout Type runs.
  final String description;

  /// The label above the run screen's counter.
  final String counterLabel;

  /// Whether the counter shows the Rounds done rather than the current one.
  final bool counterShowsRoundsDone;

  /// What tapping anywhere does, shown on the run screen while it is
  /// available.
  final String? tapHint;

  /// Whether the end screen lists each Round's time.
  final bool listsRoundTimes;
}
