import 'dart:async';

import 'package:flutter/material.dart';

import '../app.dart';
import '../format.dart';
import '../workout/workout.dart';
import 'big_clock.dart';
import 'end_view.dart';
import 'phase_colours.dart';
import 'workout_run.dart';

/// Runs a Workout full-screen.
class RunScreen extends StatefulWidget {
  const RunScreen({super.key, required this.workout, required this.getReady});

  final Workout workout;
  final Duration getReady;

  @override
  State<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends State<RunScreen> {
  /// How often the screen re-reads the run state. The state itself comes from
  /// the clock, so this only bounds how stale the display can be.
  static const _refresh = Duration(milliseconds: 100);

  late final AppServices _services;
  late final WorkoutRun _run;
  Timer? _ticker;

  /// The instant up to which cues have been played.
  late DateTime _cuesPlayedUpTo;

  @override
  void initState() {
    super.initState();
    _services = AppServices.of(context);
    _run = WorkoutRun(
      workout: widget.workout,
      startedAt: _services.clock.now(),
      getReady: widget.getReady,
    );
    _cuesPlayedUpTo = _run.startedAt;
    unawaited(_services.keepAlive.start(workoutName: widget.workout.name));
    _ticker = Timer.periodic(_refresh, (_) => _tick());
  }

  void _tick() {
    final now = _services.clock.now();
    _playCuesUpTo(now);
    setState(() {});
    if (_run.stateAt(now).isDone) _endRun();
  }

  /// No more cues or updates, and the phone returns to normal.
  void _endRun() {
    _ticker?.cancel();
    unawaited(_services.keepAlive.stop());
  }

  void _playCuesUpTo(DateTime now) {
    if (!now.isAfter(_cuesPlayedUpTo)) return;
    _play(_run.cuesBetween(_cuesPlayedUpTo, now));
    _cuesPlayedUpTo = now;
  }

  void _play(List<Cue> cues) {
    final player = _services.cuePlayer;
    for (final cue in cues) {
      switch (cue) {
        case Cue.countdownTick:
          player.countdownTick();
        case Cue.phaseStart:
          player.phaseStart();
        case Cue.end:
          player.end();
      }
    }
  }

  @override
  void dispose() {
    // Covers leaving the run screen by any route, e.g. the system back button.
    _endRun();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = _run.stateAt(_services.clock.now());
    if (state.isDone) return EndView(workout: widget.workout, state: state);
    return _RunView(
      workout: widget.workout,
      state: state,
      onAction: _act,
      onStop: _stop,
    );
  }

  /// Passes the athlete's command to the run, then shows its effect, and
  /// plays the cues it causes, at once.
  void _act(RunAction action) {
    final now = _services.clock.now();
    _playCuesUpTo(now);
    _play(_run.act(action, now));
    setState(() {});
    if (_run.stateAt(now).isDone) _endRun();
  }

  /// Abandons the run: no more cues or updates, even while the screen is
  /// still animating away.
  void _stop() {
    _endRun();
    Navigator.of(context).pop();
  }
}

/// Layout B, "counter first": phase label on top, the Round counter in the
/// top third, the clock in the bottom two thirds, and a darker band along
/// the bottom.
class _RunView extends StatelessWidget {
  const _RunView({
    required this.workout,
    required this.state,
    required this.onAction,
    required this.onStop,
  });

  final Workout workout;
  final RunState state;
  final ValueChanged<RunAction> onAction;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final bg = phaseColour(state.phase);
    final fg = textColourOn(bg);
    final counter = _counterOf(workout, state);
    final canTap = state.actions.contains(RunAction.tap);
    TextStyle text(double size, [FontWeight weight = FontWeight.w700]) =>
        TextStyle(color: fg, fontSize: size, fontWeight: weight);

    return Scaffold(
      key: const Key('run-screen'),
      backgroundColor: bg,
      body: Column(
        children: [
          Expanded(
            // The whole area above the band is the tap target, so a knuckle
            // anywhere will do.
            child: GestureDetector(
              key: const Key('tap-target'),
              behavior: HitTestBehavior.opaque,
              onTap: canTap ? () => onAction(RunAction.tap) : null,
              child: SafeArea(
                bottom: false,
                child: Stack(
                  children: [
                    Column(
                      children: [
                        const SizedBox(height: 12),
                        Text(
                          _phaseLabel(state.phase),
                          style: text(24, FontWeight.w900),
                        ),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                counter.label,
                                style: text(16).copyWith(letterSpacing: 2),
                              ),
                              Flexible(
                                child: FittedBox(
                                  child: Text(
                                    '${counter.value}',
                                    style: text(160, FontWeight.w900),
                                  ),
                                ),
                              ),
                              if (counter.total case final total?)
                                Text('of $total', style: text(24)),
                            ],
                          ),
                        ),
                        Divider(
                          color: fg.withValues(alpha: 0.4),
                          indent: 32,
                          endIndent: 32,
                          thickness: 2,
                        ),
                        Expanded(
                          flex: 2,
                          child: Column(
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: BigClock(
                                    state.clockCountsUp
                                        ? formatElapsed(state.clock)
                                        : formatRemaining(state.clock),
                                    color: fg,
                                  ),
                                ),
                              ),
                              if (_secondaryLine(workout, state)
                                  case final line?)
                                Text(line, style: text(20)),
                              if (canTap)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    _tapHint(workout),
                                    style: text(
                                      13,
                                    ).copyWith(letterSpacing: 1.5),
                                  ),
                                ),
                              const SizedBox(height: 12),
                              if (workout.notes.isNotEmpty)
                                _Notes(workout.notes, color: fg),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      left: 4,
                      top: 4,
                      child: IconButton(
                        tooltip: 'Stop',
                        icon: Icon(
                          Icons.close,
                          color: fg.withValues(alpha: 0.7),
                        ),
                        onPressed: () => _confirmStop(context, onStop),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _ActionBand(
            workout: workout,
            actions: state.actions,
            onAction: onAction,
            background: Color.lerp(bg, Colors.black, 0.25)!,
            foreground: fg,
          ),
        ],
      ),
    );
  }
}

/// What the top third counts: its label, the number, and the total if any.
typedef _Counter = ({String label, int value, int? total});

_Counter _counterOf(Workout workout, RunState state) =>
    switch (workout.params) {
      AmrapParams() => (
        label: 'ROUNDS DONE',
        value: state.roundsDone,
        total: null,
      ),
      // An EMOM Round is a minute.
      EmomParams() => (
        label: 'MINUTE',
        value: state.round,
        total: state.totalRounds,
      ),
      _ => (label: 'ROUND', value: state.round, total: state.totalRounds),
    };

/// The line below the clock, if the Workout Type has one.
String? _secondaryLine(Workout workout, RunState state) =>
    switch ((workout.params, state.lastRoundTime)) {
      (AmrapParams() || RoundsParams(), final last?) =>
        'Last Round ${formatElapsed(last)}',
      _ => null,
    };

/// What tapping anywhere does, shown while it is available.
String _tapHint(Workout workout) => switch (workout.params) {
  AmrapParams() => 'TAP ANYWHERE TO COUNT A ROUND',
  RoundsParams() => 'TAP ANYWHERE WHEN ROUND IS DONE',
  _ => 'TAP ANYWHERE',
};

/// The darker band along the bottom: large full-width buttons for the
/// commands available right now, or the Workout name when there are none.
class _ActionBand extends StatelessWidget {
  const _ActionBand({
    required this.workout,
    required this.actions,
    required this.onAction,
    required this.background,
    required this.foreground,
  });

  final Workout workout;
  final Set<RunAction> actions;
  final ValueChanged<RunAction> onAction;
  final Color background;
  final Color foreground;

  /// The band's buttons, in order. Tapping is not one: it has the whole
  /// screen above the band.
  static const _buttons = [
    (RunAction.undo, 'UNDO'),
    (RunAction.skipRest, 'SKIP REST'),
    (RunAction.finish, 'FINISH'),
  ];

  @override
  Widget build(BuildContext context) {
    final buttons = [
      for (final (action, label) in _buttons)
        if (actions.contains(action)) (action, label),
    ];
    return ColoredBox(
      color: background,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            height: 64,
            width: double.infinity,
            child: buttons.isEmpty
                ? Center(
                    child: Text(
                      workout.name,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : Row(
                    children: [
                      for (final (action, label) in buttons)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: foreground.withValues(
                                  alpha: 0.15,
                                ),
                                foregroundColor: foreground,
                                minimumSize: const Size.fromHeight(64),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () => onAction(action),
                              child: Text(
                                label,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// The Workout's Notes in small text below the clock. Long Notes are cut
/// short so the clock keeps its share of the screen.
class _Notes extends StatelessWidget {
  const _Notes(this.notes, {required this.color});

  final String notes;
  final Color color;

  static const _maxLines = 4;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
      child: Text(
        notes,
        textAlign: TextAlign.center,
        maxLines: _maxLines,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color.withValues(alpha: 0.75),
          fontSize: 13,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}

/// Asks before abandoning the run; confirming calls [onStop], which returns
/// Home with no end screen.
Future<void> _confirmStop(BuildContext context, VoidCallback onStop) async {
  final stop = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Stop the Workout?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Stop'),
        ),
      ],
    ),
  );
  if (stop == true && context.mounted) onStop();
}

String _phaseLabel(RunPhase phase) => switch (phase) {
  RunPhase.getReady => 'GET READY',
  RunPhase.work => 'WORK',
  RunPhase.rest => 'REST',
  RunPhase.done => 'DONE',
};
