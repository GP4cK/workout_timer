import '../workout/workout.dart';

enum RunPhase { getReady, work, rest, done }

/// A sound the run asks for at one instant.
enum Cue {
  /// One of the 3-2-1 beeps before a timed transition.
  countdownTick,

  /// Entering a work or rest phase.
  phaseStart,

  /// The run reached done.
  end,
}

/// A command the athlete can give during a run.
enum RunAction {
  /// Tapping anywhere on the screen.
  tap,

  /// Taking back the last tap.
  undo,
}

/// How many seconds before a timed transition the countdown ticks start.
const _countdownTicks = 3;

/// Everything the run screen shows at one instant.
class RunState {
  const RunState({
    required this.phase,
    required this.round,
    required this.totalRounds,
    required this.clock,
    required this.clockCountsUp,
    required this.roundsDone,
    required this.roundTimes,
    required this.totalElapsed,
    required this.actions,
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

  /// The time of each Round the athlete has counted, in order. Empty for
  /// Workout Types whose Rounds are timed by the clock.
  final List<Duration> roundTimes;

  /// Time since the end of Get Ready.
  final Duration totalElapsed;

  /// The commands the athlete can give right now.
  final Set<RunAction> actions;

  bool get isDone => phase == RunPhase.done;

  /// The time of the last counted Round, or null before the first.
  Duration? get lastRoundTime => roundTimes.lastOrNull;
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
    required this.getReady,
  }) : _timeline = _timelineOf(workout.params);

  final Workout workout;
  final DateTime startedAt;
  final Duration getReady;
  final List<_Interval> _timeline;

  int? get _totalRounds => switch (workout.params) {
    TabataParams(:final rounds) => rounds,
    EmomParams(:final minutes) => minutes,
    AmrapParams() => null,
  };

  /// Whether the athlete counts Rounds by tapping (AMRAP), rather than the
  /// timeline counting them.
  bool get _roundsCountedByTaps => workout.params is AmrapParams;

  /// The athlete's commands, with their offset from [startedAt], in order.
  final List<(Duration, RunAction)> _actions = [];

  RunState stateAt(DateTime now) {
    final elapsed = _sinceStart(now);
    final roundTimes = _roundTimesUpTo(elapsed);

    if (elapsed < getReady) {
      return RunState(
        phase: RunPhase.getReady,
        round: 1,
        totalRounds: _totalRounds,
        clock: getReady - elapsed,
        clockCountsUp: false,
        roundsDone: 0,
        roundTimes: const [],
        totalElapsed: Duration.zero,
        actions: const {},
      );
    }

    final sinceGo = elapsed - getReady;
    var intervalStart = Duration.zero;
    for (final interval in _timeline) {
      final intervalEnd = intervalStart + interval.length;
      if (sinceGo < intervalEnd) {
        if (_roundsCountedByTaps) {
          return RunState(
            phase: interval.phase,
            round: roundTimes.length + 1,
            totalRounds: _totalRounds,
            clock: intervalEnd - sinceGo,
            clockCountsUp: false,
            roundsDone: roundTimes.length,
            roundTimes: roundTimes,
            totalElapsed: sinceGo,
            actions: {RunAction.tap, if (roundTimes.isNotEmpty) RunAction.undo},
          );
        }
        return RunState(
          phase: interval.phase,
          round: interval.round,
          totalRounds: _totalRounds,
          clock: intervalEnd - sinceGo,
          clockCountsUp: false,
          roundsDone: interval.phase == RunPhase.rest
              ? interval.round
              : interval.round - 1,
          roundTimes: const [],
          totalElapsed: sinceGo,
          actions: const {},
        );
      }
      intervalStart = intervalEnd;
    }

    final total = intervalStart;
    // A partial Round at the end is not counted.
    final roundsDone = _roundsCountedByTaps
        ? roundTimes.length
        : _timeline.last.round;
    return RunState(
      phase: RunPhase.done,
      round: roundsDone,
      totalRounds: _totalRounds,
      clock: total,
      clockCountsUp: true,
      roundsDone: roundsDone,
      roundTimes: roundTimes,
      totalElapsed: total,
      actions: const {},
    );
  }

  /// The athlete taps the screen: in an AMRAP, counts a completed Round.
  /// Ignored when tapping isn't available at [now].
  void tap(DateTime now) => _record(now, RunAction.tap);

  /// Takes back the last counted Round; its time joins the current Round's
  /// again. Ignored when undo isn't available at [now].
  void undo(DateTime now) => _record(now, RunAction.undo);

  void _record(DateTime now, RunAction action) {
    if (!stateAt(now).actions.contains(action)) return;
    _actions.add((_sinceStart(now), action));
  }

  Duration _sinceStart(DateTime now) {
    final elapsed = now.difference(startedAt);
    return elapsed.isNegative ? Duration.zero : elapsed;
  }

  /// The time of each counted Round, from the athlete's commands up to
  /// [elapsed] since start.
  List<Duration> _roundTimesUpTo(Duration elapsed) {
    // Each counted Round ends at a tap; undo takes the last tap back, so the
    // current Round runs from the tap before it again.
    final roundEnds = <Duration>[];
    for (final (at, action) in _actions) {
      if (at > elapsed) break;
      switch (action) {
        case RunAction.tap:
          roundEnds.add(at);
        case RunAction.undo:
          roundEnds.removeLast();
      }
    }
    return [
      for (final (i, end) in roundEnds.indexed)
        end - (i == 0 ? getReady : roundEnds[i - 1]),
    ];
  }

  /// The cues due after [after], up to and including [upTo], in order.
  ///
  /// Each cue belongs to one instant of the run, so asking for consecutive
  /// windows (each starting where the previous one ended) yields every cue
  /// exactly once, however far apart the calls are.
  List<Cue> cuesBetween(DateTime after, DateTime upTo) {
    final from = after.difference(startedAt);
    final to = upTo.difference(startedAt);
    return [
      for (final (at, cue) in _cueSchedule)
        if (at > from && at <= to) cue,
    ];
  }

  /// Every cue of the run with its offset from [startedAt], in order.
  ///
  /// Before every timed transition: a tick at 3, 2 and 1 seconds before it,
  /// except where that would land on the start of the phase itself (which
  /// already has its phase-start sound). At the transition: a phase start, or
  /// the end cue when the run is done.
  late final List<(Duration, Cue)> _cueSchedule = () {
    final phases = [_Interval(RunPhase.getReady, 1, getReady), ..._timeline];
    final schedule = <(Duration, Cue)>[];
    var start = Duration.zero;
    for (final (i, phase) in phases.indexed) {
      final end = start + phase.length;
      for (var s = _countdownTicks; s >= 1; s--) {
        final at = end - Duration(seconds: s);
        if (at > start) schedule.add((at, Cue.countdownTick));
      }
      schedule.add((end, i == phases.length - 1 ? Cue.end : Cue.phaseStart));
      start = end;
    }
    return schedule;
  }();
}

/// A fixed-length stretch of a timed Workout.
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
  EmomParams(:final minutes) => [
    for (var r = 1; r <= minutes; r++)
      _Interval(RunPhase.work, r, EmomParams.round),
  ],
  // A single countdown: Rounds are counted by the athlete, not the clock.
  AmrapParams(:final duration) => [_Interval(RunPhase.work, 1, duration)],
};
