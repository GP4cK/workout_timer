/// Plays the audible cues of a Workout run. Deliberately dumb: the Workout Run
/// decides which cue is due and when; implementations only make the sound.
abstract interface class CuePlayer {
  /// One of the 3-2-1 beeps before a timed transition.
  void countdownTick();

  /// Entering a work or rest phase.
  void phaseStart();

  /// The run reached done.
  void end();
}
