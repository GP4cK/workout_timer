import 'workout.dart';

/// The Get Ready duration on a fresh install.
const defaultGetReady = Duration(seconds: 5);

/// Where saved Workouts and the app-wide settings live.
abstract interface class WorkoutStore {
  /// All saved Workouts, in creation order.
  Future<List<Workout>> list();

  /// Creates the Workout, or replaces the saved one with the same id.
  Future<void> save(Workout workout);

  Future<void> delete(String id);

  /// The Get Ready duration used by every run: [defaultGetReady] until set.
  Future<Duration> getReady();

  Future<void> setGetReady(Duration getReady);
}

/// How a [WorkoutStore] keeps its Workouts in a list.
extension SavedWorkouts on List<Workout> {
  /// Adds [workout] at the end, or replaces the one with the same id in
  /// place, so the list stays in creation order.
  void replaceOrAdd(Workout workout) {
    final i = indexWhere((w) => w.id == workout.id);
    if (i == -1) {
      add(workout);
    } else {
      this[i] = workout;
    }
  }
}
