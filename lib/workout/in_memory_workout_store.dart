import 'workout.dart';
import 'workout_store.dart';

/// Keeps Workouts in memory only; they are lost when the app closes.
class InMemoryWorkoutStore implements WorkoutStore {
  final List<Workout> _workouts = [];
  Duration _getReady = defaultGetReady;

  @override
  Future<List<Workout>> list() async => List.unmodifiable(_workouts);

  @override
  Future<void> save(Workout workout) async {
    final i = _workouts.indexWhere((w) => w.id == workout.id);
    if (i == -1) {
      _workouts.add(workout);
    } else {
      _workouts[i] = workout;
    }
  }

  @override
  Future<void> delete(String id) async =>
      _workouts.removeWhere((w) => w.id == id);

  @override
  Future<Duration> getReady() async => _getReady;

  @override
  Future<void> setGetReady(Duration getReady) async => _getReady = getReady;
}
