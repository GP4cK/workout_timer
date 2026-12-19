import 'package:flutter/material.dart';

import '../workout/workout.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Workout')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('EMOM'),
            subtitle: const Text('A new Round every minute'),
            onTap: () => _open(context, const EmomForm()),
          ),
          ListTile(
            title: const Text('Tabata'),
            subtitle: const Text('Work and rest alternating'),
            onTap: () => _open(context, const TabataForm()),
          ),
          ListTile(
            title: const Text('Rounds'),
            subtitle: const Text('Untimed work, then a timed rest'),
            onTap: () => _open(context, const RoundsForm()),
          ),
          ListTile(
            title: const Text('AMRAP'),
            subtitle: const Text('As many Rounds as possible in a set time'),
            onTap: () => _open(context, const AmrapForm()),
          ),
        ],
      ),
    );
  }
}

/// The form of [intent]'s saved Workout's Workout Type, filled from it.
Widget savedWorkoutForm(FromSavedWorkout intent) =>
    switch (intent.original.params) {
      EmomParams() => EmomForm(intent: intent),
      TabataParams() => TabataForm(intent: intent),
      RoundsParams() => RoundsForm(intent: intent),
      AmrapParams() => AmrapForm(intent: intent),
    };
