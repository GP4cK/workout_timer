import 'package:flutter/material.dart';

import '../app.dart';
import '../form/workout_type_picker.dart';
import '../run/run_screen.dart';
import '../settings/settings_screen.dart';
import '../workout/workout.dart';
import '../workout/workout_store.dart';

/// The list of saved Workouts.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Workout>? _workouts;

  /// Loaded with the list, so starting a Workout needs no extra wait.
  Duration _getReady = defaultGetReady;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_workouts == null) _reload();
  }

  Future<void> _reload() async {
    final store = AppServices.of(context).store;
    final workouts = await store.list();
    final getReady = await store.getReady();
    if (!mounted) return;
    setState(() {
      _workouts = workouts;
      _getReady = getReady;
    });
  }

  Future<void> _openSettings() async {
    await Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const SettingsScreen()));
    await _reload();
  }

  Future<void> _create() async {
    await Navigator.of(context).push<Workout>(
      MaterialPageRoute(builder: (_) => const WorkoutTypePicker()),
    );
    await _reload();
  }

  void _start(Workout workout) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RunScreen(workout: workout, getReady: _getReady),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final workouts = _workouts;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workouts'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
          ),
        ],
      ),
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
