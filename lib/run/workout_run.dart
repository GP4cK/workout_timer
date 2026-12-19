import '../workout/workout.dart';

enum RunPhase { getReady, work, rest, done }

/// What the athlete can do to a run.
enum RunCommand {
  /// Tapping anywhere on the screen: ends a Round's work.
  tap,

  /// Takes back the last tap, as if it never happened.
  undo,

  /// Ends the rest early and starts the next Round now.
  skipRest,

  /// Ends the run now; a Round whose work isn't done doesn't count.
  finish,
}

/// A sound the run asks for at one instant.
enum Cue {
  /// One of the 3-2-1 beeps before a timed transition.
  countdownTick,

  /// Entering a work or rest phase.
  phaseStart,

  /// The run reached done.
  end,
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
    required this.totalElapsed,
    this.available = const {},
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

  /// The commands the athlete can give right now.
  final Set<RunCommand> available;

  bool get isDone => phase == RunPhase.done;
}

/// One run of a Workout: the timer engine.
///
/// The state is derived from the wall-clock time elapsed since [startedAt]
/// plus the commands the athlete gave, never by counting ticks, so asking for
/// the state at any instant (however far apart the calls are) gives the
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

  /// The commands given so far, in order, with their offset from [startedAt].
  final List<(Duration, RunCommand)> _commands = [];

  RunState stateAt(DateTime now) {
    final at = _offset(now);
    final phases = _phasesUpTo(at);
    final current = phases.last;
    final sinceGo = at < getReady ? Duration.zero : at - getReady;
    final roundsDone = phases.where((p) => p.completed).length;
    return switch (current.phase) {
      RunPhase.done => RunState(
        phase: RunPhase.done,
        round: current.round,
        totalRounds: _pattern.totalRounds,
        clock: current.start - getReady,
        clockCountsUp: true,
        roundsDone: roundsDone,
        totalElapsed: current.start - getReady,
      ),
      _ => RunState(
        phase: current.phase,
        round: current.round,
        totalRounds: _pattern.totalRounds,
        clock: switch (current.plannedEnd) {
          null => at - current.start,
          final end => end - at,
        },
        clockCountsUp: current.plannedEnd == null,
        roundsDone: roundsDone,
        totalElapsed: sinceGo,
        available: _pattern.available(current),
      ),
    };
  }

  /// Gives [command] at [now], and returns the cues it causes right away.
  ///
  /// Cues due up to [now] must already have been taken with [cuesBetween]:
  /// the returned cues are the ones the command adds at [now], and later
  /// windows of [cuesBetween] start after [now]. A command that isn't
  /// available at [now] is ignored.
  List<Cue> perform(RunCommand command, DateTime now) {
    var at = _offset(now);
    if (_commands.isNotEmpty && at < _commands.last.$1) at = _commands.last.$1;
    if (!_pattern.available(_phasesUpTo(at).last).contains(command)) {
      return const [];
    }
    final before = _cuesAt(at);
    _commands.add((at, command));
    final added = _cuesAt(at);
    for (final cue in before) {
      added.remove(cue);
    }
    return added;
  }

  /// The cues due after [after], up to and including [upTo], in order.
  ///
  /// Each cue belongs to one instant of the run, so asking for consecutive
  /// windows (each starting where the previous one ended) yields every cue
  /// exactly once, however far apart the calls are.
  List<Cue> cuesBetween(DateTime after, DateTime upTo) {
    final from = _offset(after);
    final to = _offset(upTo);
    return [
      for (final (at, cue) in _cueSchedule(to))
        if (at > from && at <= to) cue,
    ];
  }

  List<Cue> _cuesAt(Duration at) => [
    for (final (instant, cue) in _cueSchedule(at))
      if (instant == at) cue,
  ];

  Duration _offset(DateTime now) {
    final offset = now.difference(startedAt);
    return offset.isNegative ? Duration.zero : offset;
  }

  /// Every cue of the run up to [upTo], with its offset from [startedAt], in
  /// order.
  ///
  /// Before every timed transition: a tick at 3, 2 and 1 seconds before it,
  /// except where that would land on the start of the phase itself (which
  /// already has its phase-start sound). On entering a phase: a phase start,
  /// or the end cue when the run is done.
  List<(Duration, Cue)> _cueSchedule(Duration upTo) {
    final schedule = <(Duration, Cue)>[];
    for (final phase in _phasesUpTo(upTo)) {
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
          if (at > phase.start && at < (phase.end ?? plannedEnd)) {
            schedule.add((at, Cue.countdownTick));
          }
        }
      }
    }
    return schedule;
  }

  /// The run's phases from Get Ready to the one under way at [at], replaying
  /// the commands given up to then.
  List<_Phase> _phasesUpTo(Duration at) {
    final phases = [_Phase(RunPhase.getReady, 1, Duration.zero, getReady)];

    // Moves through the timed phases that run out by [t].
    void runUntil(Duration t) {
      while (true) {
        final end = phases.last.plannedEnd;
        if (end == null || end > t) return;
        final ended = phases.last..end = end;
        ended.completed = ended.phase == RunPhase.work;
        phases.add(
          ended.phase == RunPhase.getReady
              ? _pattern.firstWork(end)
              : _pattern.after(ended),
        );
      }
    }

    for (final (instant, command) in _commands) {
      if (instant > at) break;
      runUntil(instant);
      _pattern.apply(command, phases, instant);
    }
    runUntil(at);
    return phases;
  }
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

  /// Whether this is a Round's work, done in full.
  bool completed = false;

  Duration? get plannedEnd => length == null ? null : start + length!;
}

/// The timing pattern of a Workout Type: how its phases follow each other and
/// what the athlete's commands do.
sealed class _Pattern {
  const _Pattern();

  factory _Pattern.of(WorkoutParams params) => switch (params) {
    TabataParams() => _Tabata(params),
    RoundsParams() => _Rounds(params),
  };

  int? get totalRounds;

  /// The first Round's work, starting at [start].
  _Phase firstWork(Duration start);

  /// The phase following [ended], a timed phase that ran out.
  _Phase after(_Phase ended);

  Set<RunCommand> available(_Phase current) => const {};

  /// Applies [command], given at [at] during the last of [phases].
  void apply(RunCommand command, List<_Phase> phases, Duration at) {}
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
  Set<RunCommand> available(_Phase current) => switch (current.phase) {
    RunPhase.work => const {RunCommand.tap, RunCommand.finish},
    RunPhase.rest => const {
      RunCommand.undo,
      RunCommand.skipRest,
      RunCommand.finish,
    },
    _ => const {},
  };

  @override
  void apply(RunCommand command, List<_Phase> phases, Duration at) {
    final current = phases.last;
    switch (command) {
      case RunCommand.tap:
        current
          ..end = at
          ..completed = true;
        phases.add(
          // No rest after the target Round.
          current.round == params.targetRounds
              ? _Phase(RunPhase.done, current.round, at)
              : _Phase(RunPhase.rest, current.round, at, params.rest),
        );
      case RunCommand.undo:
        // Drop the rest the tap started and carry on with the Round's work.
        phases.removeLast();
        phases.last
          ..end = null
          ..completed = false;
      case RunCommand.skipRest:
        current.end = at;
        phases.add(_Phase(RunPhase.work, current.round + 1, at));
      case RunCommand.finish:
        current.end = at;
        phases.add(_Phase(RunPhase.done, current.round, at));
    }
  }
}
