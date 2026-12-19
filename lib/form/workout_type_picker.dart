import 'package:flutter/material.dart';

import '../workout/workout.dart';
import '../workout/workout_type_display.dart';
import 'amrap_form.dart';
import 'emom_form.dart';
import 'form_intent.dart';
import 'rounds_form.dart';
import 'tabata_form.dart';

/// First step of creating a Workout: choose its Workout Type.
/// Pops with the saved Workout, or null if the athlete backed out.
class WorkoutTypePicker extends StatelessWidget {
  const WorkoutTypePicker({super.key});

  Future<void> _open(BuildContext context, Widget form) async {
    final saved = await Navigator.of(
      context,
    ).push<Workout>(MaterialPageRoute(builder: (_) => form));
    if (saved != null && context.mounted) Navigator.of(context).pop(saved);
  }

  /// The Workout Types, in the order offered.
  static const _types = <WorkoutParams>[
    EmomParams(),
    TabataParams(),
    RoundsParams(),
    AmrapParams(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Workout')),
      body: ListView(
        children: [
          for (final type in _types)
            ListTile(
              title: Text(WorkoutTypeDisplay.of(type).label),
              subtitle: Text(WorkoutTypeDisplay.of(type).description),
              onTap: () =>
                  _open(context, workoutForm(type, const CreateWorkout())),
            ),
        ],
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
