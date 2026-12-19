import 'package:flutter/material.dart';

import '../app.dart';
import '../form/form_intent.dart';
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

  Future<void> _act(_RowAction action, Workout workout) async {
    switch (action) {
      case _RowAction.edit:
        await _openForm(EditWorkout(workout));
      case _RowAction.duplicate:
        await _openForm(DuplicateWorkout(workout));
      case _RowAction.delete:
        await _delete(workout);
    }
  }

  Future<void> _openForm(FromSavedWorkout intent) async {
    await Navigator.of(context).push<Workout>(
      MaterialPageRoute(builder: (_) => savedWorkoutForm(intent)),
    );
    await _reload();
  }

  Future<void> _delete(Workout workout) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete "${workout.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await AppServices.of(context).store.delete(workout.id);
    await _reload();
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
                trailing: PopupMenuButton<_RowAction>(
                  tooltip: 'More',
                  icon: const Icon(Icons.more_vert),
                  onSelected: (action) => _act(action, w),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: _RowAction.edit, child: Text('Edit')),
                    PopupMenuItem(
                      value: _RowAction.duplicate,
                      child: Text('Duplicate'),
                    ),
                    PopupMenuItem(
                      value: _RowAction.delete,
                      child: Text('Delete'),
                    ),
                  ],
                ),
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

/// The actions in a Workout's ⋮ menu.
enum _RowAction { edit, duplicate, delete }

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
