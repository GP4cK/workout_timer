import '../workout/workout.dart';

/// Get Ready duration until it becomes an app-wide setting.
const defaultGetReady = Duration(seconds: 5);

enum RunPhase { getReady, work, rest, done }

/// Everything the run screen shows at one instant.
class RunState {
  const RunState({
    required this.phase,
    required this.round,
    required this.totalRounds,
    required this.clock,
    required this.clockCountsUp,
    required this.roundsDone,
    required this.totalElapsed,
  });

  final RunPhase phase;

  /// The current Round, starting at 1.
  final int round;

  /// How many Rounds the Workout has, or null when open-ended.
  final int? totalRounds;

  /// The value on the big clock: time left in the phase when counting down,
  /// time elapsed when counting up.
  final Duration clock;
  final bool clockCountsUp;
  final int roundsDone;

  /// Time since the end of Get Ready.
  final Duration totalElapsed;

  bool get isDone => phase == RunPhase.done;
}

/// One run of a Workout: the timer engine.
///
/// The state is derived from the wall-clock time elapsed since [startedAt],
/// never by counting ticks, so asking for the state at any instant (however
/// far apart the calls are) gives the right answer.
class WorkoutRun {
  WorkoutRun({
    required this.workout,
    required this.startedAt,
    this.getReady = defaultGetReady,
  }) : _timeline = _timelineOf(workout.params);

  final Workout workout;
  final DateTime startedAt;
  final Duration getReady;
  final List<_Interval> _timeline;

  int? get _totalRounds => switch (workout.params) {
    TabataParams(:final rounds) => rounds,
  };

  RunState stateAt(DateTime now) {
    var elapsed = now.difference(startedAt);
    if (elapsed.isNegative) elapsed = Duration.zero;

    if (elapsed < getReady) {
      return RunState(
        phase: RunPhase.getReady,
        round: 1,
        totalRounds: _totalRounds,
        clock: getReady - elapsed,
        clockCountsUp: false,
        roundsDone: 0,
        totalElapsed: Duration.zero,
      );
    }

    final sinceGo = elapsed - getReady;
    var intervalStart = Duration.zero;
    for (final interval in _timeline) {
      final intervalEnd = intervalStart + interval.length;
      if (sinceGo < intervalEnd) {
        return RunState(
          phase: interval.phase,
          round: interval.round,
          totalRounds: _totalRounds,
          clock: intervalEnd - sinceGo,
          clockCountsUp: false,
          roundsDone: interval.phase == RunPhase.rest
              ? interval.round
              : interval.round - 1,
          totalElapsed: sinceGo,
        );
      }
      intervalStart = intervalEnd;
    }

    final total = intervalStart;
    return RunState(
      phase: RunPhase.done,
      round: _timeline.last.round,
      totalRounds: _totalRounds,
      clock: total,
      clockCountsUp: true,
      roundsDone: _timeline.last.round,
      totalElapsed: total,
    );
  }
}

/// A fixed-length stretch of a timed Workout after Get Ready.
class _Interval {
  const _Interval(this.phase, this.round, this.length);

  final RunPhase phase;
  final int round;
  final Duration length;
}

List<_Interval> _timelineOf(WorkoutParams params) => switch (params) {
  TabataParams(:final work, :final rest, :final rounds) => [
    for (var r = 1; r <= rounds; r++) ...[
      _Interval(RunPhase.work, r, work),
      // No rest after the final Round.
      if (r < rounds) _Interval(RunPhase.rest, r, rest),
    ],
  ],
};
