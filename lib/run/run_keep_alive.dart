/// Keeps a run going whatever the phone does: the screen stays awake while
/// the run screen is open, and the run and its cues continue when the screen
/// locks or the app goes to the background.
///
/// The run screen starts it when a run starts and stops it when the run ends
/// or is stopped. Only `main.dart` builds the platform implementation; widget
/// tests inject a fake.
abstract interface class RunKeepAlive {
  /// Starts keeping the run alive. [workoutName] titles the ongoing
  /// notification shown while the app is in the background.
  Future<void> start({required String workoutName});

  /// Returns the phone to normal behaviour. Safe to call when not started.
  Future<void> stop();
}
