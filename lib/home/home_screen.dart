import 'package:flutter/material.dart';

import '../app.dart';
import '../confirm.dart';
import '../form/form_intent.dart';
import '../form/workout_type_picker.dart';
import '../run/run_screen.dart';
import '../settings/settings_screen.dart';
import '../workout/workout.dart';
import '../workout/workout_store.dart';
import 'workout_card.dart';

/// The saved Workouts, as cards that open their run screens.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Workout>? _workouts;

  /// Loaded with the list, so opening a Workout needs no extra wait.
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
    final type = await pickWorkoutType(context);
    if (type == null || !mounted) return;
    await Navigator.of(context).push<Workout>(
      MaterialPageRoute(
        builder: (_) => workoutForm(type, const CreateWorkout()),
      ),
    );
    await _reload();
  }

  void _openWorkout(Workout workout) {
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
    final confirmed = await confirm(
      context,
      title: 'Delete "${workout.name}"?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;
    await AppServices.of(context).store.delete(workout.id);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final workouts = _workouts;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('Workouts'),
            actions: [
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings),
                onPressed: _openSettings,
              ),
            ],
          ),
          switch (workouts) {
            null => const SliverToBoxAdapter(),
            [] => const SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyHint(),
            ),
            _ => SliverPadding(
              // Room below the last card for the New Workout button.
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
              sliver: SliverList.separated(
                itemCount: workouts.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _card(workouts[i]),
              ),
            ),
          },
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        tooltip: 'New Workout',
        onPressed: _create,
        icon: const Icon(Icons.add),
        label: const Text('New Workout'),
      ),
    );
  }

  Widget _card(Workout w) => WorkoutCard(
    workout: w,
    onOpen: () => _openWorkout(w),
    menu: PopupMenuButton<_RowAction>(
      tooltip: 'More',
      icon: const Icon(Icons.more_vert),
      onSelected: (action) => _act(action, w),
      itemBuilder: (_) => const [
        PopupMenuItem(value: _RowAction.edit, child: Text('Edit')),
        PopupMenuItem(value: _RowAction.duplicate, child: Text('Duplicate')),
        PopupMenuItem(value: _RowAction.delete, child: Text('Delete')),
      ],
    ),
  );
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
