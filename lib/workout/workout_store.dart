import 'workout.dart';

/// Where saved Workouts live.
abstract interface class WorkoutStore {
  /// All saved Workouts, in creation order.
  Future<List<Workout>> list();

  /// Creates the Workout, or replaces the saved one with the same id.
  Future<void> save(Workout workout);

  Future<void> delete(String id);
}
