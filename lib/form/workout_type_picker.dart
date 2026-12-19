import 'package:flutter/material.dart';

import '../workout/workout.dart';
import '../workout/workout_type_display.dart';
import 'amrap_form.dart';
import 'emom_form.dart';
import 'form_intent.dart';
import 'rounds_form.dart';
import 'tabata_form.dart';

/// First step of creating a Workout: a bottom sheet to choose its Workout
/// Type. Completes with the chosen type, or null if the athlete dismissed it.
Future<WorkoutParams?> pickWorkoutType(BuildContext context) =>
    showModalBottomSheet<WorkoutParams>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _WorkoutTypeSheet(),
    );

class _WorkoutTypeSheet extends StatelessWidget {
  const _WorkoutTypeSheet();

  /// The Workout Types, in the order offered.
  static const _types = <WorkoutParams>[
    EmomParams(),
    TabataParams(),
    RoundsParams(),
    AmrapParams(),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'New Workout',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            for (final type in _types)
              ListTile(
                title: Text(WorkoutTypeDisplay.of(type).label),
                subtitle: Text(WorkoutTypeDisplay.of(type).description),
                onTap: () => Navigator.of(context).pop(type),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// The form of [type]'s Workout Type, opened for [intent].
Widget workoutForm(WorkoutParams type, WorkoutFormIntent intent) =>
    switch (type) {
      EmomParams() => EmomForm(intent: intent),
      TabataParams() => TabataForm(intent: intent),
      RoundsParams() => RoundsForm(intent: intent),
      AmrapParams() => AmrapForm(intent: intent),
    };

/// The form of [intent]'s saved Workout's Workout Type, filled from it.
Widget savedWorkoutForm(FromSavedWorkout intent) =>
    workoutForm(intent.original.params, intent);
