/// Keeps the screen awake during a Workout.
abstract interface class RunKeepAlive {
  /// Prevents the screen from timing out.
  Future<void> start();

  /// Restores the normal screen timeout. Safe to call when not started.
  Future<void> stop();
}
