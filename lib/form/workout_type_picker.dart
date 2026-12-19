import 'package:flutter/material.dart';

import '../workout/workout.dart';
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
          const ListTile(title: Text('EMOM'), enabled: false),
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
          const ListTile(title: Text('AMRAP'), enabled: false),
        ],
      ),
    );
  }
}
