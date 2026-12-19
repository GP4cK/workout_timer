import 'package:flutter/material.dart';

import '../app.dart';
import '../form/workout_type_picker.dart';
import '../run/run_screen.dart';
import '../workout/workout.dart';

/// The list of saved Workouts.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Workout>? _workouts;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_workouts == null) _reload();
  }

  Future<void> _reload() async {
    final workouts = await AppServices.of(context).store.list();
    if (mounted) setState(() => _workouts = workouts);
  }

  Future<void> _create() async {
    await Navigator.of(context).push<Workout>(
      MaterialPageRoute(builder: (_) => const WorkoutTypePicker()),
    );
    await _reload();
  }

  void _start(Workout workout) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => RunScreen(workout: workout)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final workouts = _workouts;
    return Scaffold(
      appBar: AppBar(title: const Text('Workouts')),
      body: switch (workouts) {
        null => const SizedBox.shrink(),
        [] => const _EmptyHint(),
        _ => ListView(
          children: [
            for (final w in workouts)
              ListTile(
                title: Text(w.name),
                subtitle: w.notes.isEmpty
                    ? null
                    : Text(
                        w.notes,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                onTap: () => _start(w),
              ),
          ],
        ),
      },
      floatingActionButton: FloatingActionButton(
        tooltip: 'New Workout',
        onPressed: _create,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          'No Workouts yet.\nPress + to create one.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}
