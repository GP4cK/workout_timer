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
  /// Tapping anywhere on the screen: counts a Round (AMRAP) or ends a
  /// Round's work (Rounds).
  tap,

  /// Taking back the last tap, as if it never happened.
  undo,

  /// Ending a rest early to start the next Round now.
  skipRest,

  /// Ending the run now; a Round whose work isn't done doesn't count.
  finish,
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
/// The state is derived from the wall-clock time elapsed since [startedAt]
/// plus the athlete's recorded commands, never by counting ticks, so asking
/// for the state at any instant (however far apart the calls are) gives the
/// right answer.
class WorkoutRun {
  WorkoutRun({
    required this.workout,
    required this.startedAt,
    required this.getReady,
  }) : _pattern = _Pattern.of(workout.params);

  final Workout workout;
  final DateTime startedAt;
  final Duration getReady;
  final _Pattern _pattern;

  /// The athlete's commands, with their offset from [startedAt], in order.
  final List<(Duration, RunAction)> _actions = [];

  RunState stateAt(DateTime now) {
    final at = _sinceStart(now);
    final run = _replayUpTo(at);
    final current = run.current;
    final roundTimes = List<Duration>.unmodifiable(run.roundTimes);
    // Rounds completed by the clock, plus those the athlete counted.
    final roundsDone =
        run.phases.where((p) => p.completedRound).length + roundTimes.length;

    if (current.phase == RunPhase.done) {
      // Finishing during Get Ready leaves no time after it.
      final total = current.start < getReady
          ? Duration.zero
          : current.start - getReady;
      return RunState(
        phase: RunPhase.done,
        round: current.round,
        totalRounds: _pattern.totalRounds,
        clock: total,
        clockCountsUp: true,
        roundsDone: roundsDone,
        roundTimes: roundTimes,
        totalElapsed: total,
        actions: const {},
      );
    }
    return RunState(
      phase: current.phase,
      round: current.round,
      totalRounds: _pattern.totalRounds,
      clock: switch (current.plannedEnd) {
        null => at - current.start,
        final end => end - at,
      },
      clockCountsUp: current.plannedEnd == null,
      roundsDone: roundsDone,
      roundTimes: roundTimes,
      totalElapsed: at < getReady ? Duration.zero : at - getReady,
      actions: _pattern.actions(run),
    );
  }

  /// The athlete gives [action] at [now]. Returns the cues it causes at
  /// [now], e.g. the rest starting on a tap, or the end on Finish.
  ///
  /// Cues due up to [now] must already have been taken with [cuesBetween],
  /// whose later windows start after [now]. Ignored, with no cues, when
  /// [action] isn't available at [now].
  List<Cue> act(RunAction action, DateTime now) {
    var at = _sinceStart(now);
    if (_actions.isNotEmpty && at < _actions.last.$1) at = _actions.last.$1;
    if (!_pattern.actions(_replayUpTo(at)).contains(action)) return const [];
    final before = _cuesAt(at);
    _actions.add((at, action));
    final caused = _cuesAt(at);
    for (final cue in before) {
      caused.remove(cue);
    }
    return caused;
  }

  /// The cues due after [after], up to and including [upTo], in order.
  ///
  /// Each cue belongs to one instant of the run, and a command only changes
  /// the cues from its own instant on, so asking for consecutive windows
  /// (each starting where the previous one ended) yields every cue exactly
  /// once, however far apart the calls are.
  List<Cue> cuesBetween(DateTime after, DateTime upTo) {
    final from = after.difference(startedAt);
    final to = _sinceStart(upTo);
    return [
      for (final (at, cue) in _cueScheduleUpTo(to))
        if (at > from && at <= to) cue,
    ];
  }

  List<Cue> _cuesAt(Duration at) => [
    for (final (instant, cue) in _cueScheduleUpTo(at))
      if (instant == at) cue,
  ];

  Duration _sinceStart(DateTime now) {
    final elapsed = now.difference(startedAt);
    return elapsed.isNegative ? Duration.zero : elapsed;
  }

  /// Every cue of the run up to [upTo], with its offset from [startedAt], in
  /// order.
  ///
  /// Before every timed transition: a tick at 3, 2 and 1 seconds before it,
  /// except where that would land on the start of the phase itself (which
  /// already has its phase-start sound). On entering a phase: a phase start,
  /// or the end cue when the run is done.
  List<(Duration, Cue)> _cueScheduleUpTo(Duration upTo) {
    final schedule = <(Duration, Cue)>[];
    for (final phase in _replayUpTo(upTo).phases) {
      switch (phase.phase) {
        case RunPhase.getReady:
          break;
        case RunPhase.work || RunPhase.rest:
          schedule.add((phase.start, Cue.phaseStart));
        case RunPhase.done:
          schedule.add((phase.start, Cue.end));
      }
      if (phase.plannedEnd case final plannedEnd?) {
        for (var s = _countdownTicks; s >= 1; s--) {
          final at = plannedEnd - Duration(seconds: s);
          // A phase cut short by a command loses its remaining ticks.
          if (at > phase.start && at < (phase.end ?? plannedEnd)) {
            schedule.add((at, Cue.countdownTick));
          }
        }
      }
    }
    return schedule;
  }

  /// The run from Get Ready to the phase under way at [at], replaying the
  /// athlete's commands given up to then.
  _Replay _replayUpTo(Duration at) {
    final run = _Replay(_Phase(RunPhase.getReady, 1, Duration.zero, getReady));

    // Moves on through the timed phases that run out by [t].
    void runUntil(Duration t) {
      while (true) {
        final ended = run.current;
        final end = ended.plannedEnd;
        if (end == null || end > t) return;
        ended.end = end;
        if (ended.phase == RunPhase.getReady) {
          run.phases.add(_pattern.firstWork(end));
        } else {
          ended.completedRound = _pattern.completesRound(ended);
          run.phases.add(_pattern.after(ended));
        }
      }
    }

    for (final (instant, action) in _actions) {
      if (instant > at) break;
      runUntil(instant);
      _pattern.apply(action, run, instant);
    }
    runUntil(at);
    return run;
  }
}

/// A run replayed up to some instant.
class _Replay {
  _Replay(_Phase getReady) : phases = [getReady];

  /// From Get Ready to the phase under way.
  final List<_Phase> phases;

  /// The time of each Round the athlete has counted, in order.
  final List<Duration> roundTimes = [];

  _Phase get current => phases.last;
}

/// One phase of a run, from [start] (an offset from the run's start).
class _Phase {
  _Phase(this.phase, this.round, this.start, [this.length]);

  final RunPhase phase;
  final int round;
  final Duration start;

  /// How long a timed phase lasts; null for untimed work and for done.
  final Duration? length;

  /// When the phase ended, once it has.
  Duration? end;

  /// Whether this phase running out completed a Round timed by the clock.
  bool completedRound = false;

  Duration? get plannedEnd => length == null ? null : start + length!;
}

/// The timing pattern of a Workout Type: how its phases follow each other and
/// what the athlete's commands do.
sealed class _Pattern {
  const _Pattern();

  factory _Pattern.of(WorkoutParams params) => switch (params) {
    TabataParams() => _Tabata(params),
    EmomParams() => _Emom(params),
    RoundsParams() => _Rounds(params),
    AmrapParams() => _Amrap(params),
  };

  int? get totalRounds;

  /// The first Round's work, starting at [start].
  _Phase firstWork(Duration start);

  /// The phase following [ended], a timed phase that ran out.
  _Phase after(_Phase ended);

  /// Whether [ended], a timed phase that ran out, completed a Round.
  bool completesRound(_Phase ended) => ended.phase == RunPhase.work;

  /// The commands available in [run]'s current phase.
  Set<RunAction> actions(_Replay run) => const {};

  /// Applies [action], given at [at], to [run].
  void apply(RunAction action, _Replay run, Duration at) {}
}

class _Tabata extends _Pattern {
  const _Tabata(this.params);

  final TabataParams params;

  @override
  int get totalRounds => params.rounds;

  @override
  _Phase firstWork(Duration start) =>
      _Phase(RunPhase.work, 1, start, params.work);

  @override
  _Phase after(_Phase ended) {
    final end = ended.end!;
    return switch (ended.phase) {
      // No rest after the final Round.
      RunPhase.work when ended.round == params.rounds => _Phase(
        RunPhase.done,
        ended.round,
        end,
      ),
      RunPhase.work => _Phase(RunPhase.rest, ended.round, end, params.rest),
      _ => _Phase(RunPhase.work, ended.round + 1, end, params.work),
    };
  }
}

/// Back-to-back one-minute Rounds.
class _Emom extends _Pattern {
  const _Emom(this.params);

  final EmomParams params;

  @override
  int get totalRounds => params.minutes;

  @override
  _Phase firstWork(Duration start) =>
      _Phase(RunPhase.work, 1, start, EmomParams.round);

  @override
  _Phase after(_Phase ended) => ended.round == params.minutes
      ? _Phase(RunPhase.done, ended.round, ended.end!)
      : _Phase(RunPhase.work, ended.round + 1, ended.end!, EmomParams.round);
}

/// Untimed work ended by a tap, then a timed rest.
class _Rounds extends _Pattern {
  const _Rounds(this.params);

  final RoundsParams params;

  @override
  int? get totalRounds => params.targetRounds;

  @override
  _Phase firstWork(Duration start) => _Phase(RunPhase.work, 1, start);

  @override
  _Phase after(_Phase ended) =>
      _Phase(RunPhase.work, ended.round + 1, ended.end!);

  @override
  Set<RunAction> actions(_Replay run) => switch (run.current.phase) {
    RunPhase.getReady => const {RunAction.finish},
    RunPhase.work => const {RunAction.tap, RunAction.finish},
    RunPhase.rest => const {
      RunAction.undo,
      RunAction.skipRest,
      RunAction.finish,
    },
    _ => const {},
  };

  @override
  void apply(RunAction action, _Replay run, Duration at) {
    final current = run.current..end = at;
    switch (action) {
      case RunAction.tap:
        run.roundTimes.add(at - current.start);
        run.phases.add(
          // No rest after the target Round.
          current.round == params.targetRounds
              ? _Phase(RunPhase.done, current.round, at)
              : _Phase(RunPhase.rest, current.round, at, params.rest),
        );
      case RunAction.undo:
        // Drop the rest the tap started: the Round's work carries on from
        // its original start.
        run.phases.removeLast();
        run.current.end = null;
        run.roundTimes.removeLast();
      case RunAction.skipRest:
        run.phases.add(_Phase(RunPhase.work, current.round + 1, at));
      case RunAction.finish:
        run.phases.add(_Phase(RunPhase.done, current.round, at));
    }
  }
}

/// A single countdown during which the athlete counts Rounds by tapping.
class _Amrap extends _Pattern {
  const _Amrap(this.params);

  final AmrapParams params;

  @override
  int? get totalRounds => null;

  @override
  _Phase firstWork(Duration start) =>
      _Phase(RunPhase.work, 1, start, params.duration);

  @override
  _Phase after(_Phase ended) => _Phase(RunPhase.done, ended.round, ended.end!);

  /// The countdown running out leaves a partial Round: only taps count.
  @override
  bool completesRound(_Phase ended) => false;

  @override
  Set<RunAction> actions(_Replay run) => switch (run.current.phase) {
    RunPhase.work => {
      RunAction.tap,
      if (run.roundTimes.isNotEmpty) RunAction.undo,
    },
    _ => const {},
  };

  @override
  void apply(RunAction action, _Replay run, Duration at) {
    switch (action) {
      case RunAction.tap:
        // The current Round started where the counted ones left off.
        final roundStart = run.roundTimes.fold(
          run.current.start,
          (start, time) => start + time,
        );
        run.roundTimes.add(at - roundStart);
      case RunAction.undo:
        // Its time joins the current Round's again.
        run.roundTimes.removeLast();
      case RunAction.skipRest || RunAction.finish:
        break;
    }
  }
}
