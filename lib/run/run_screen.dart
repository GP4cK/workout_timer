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
    _ticker = Timer.periodic(_refresh, (_) => _tick());
  }

  void _tick() {
    final now = _services.clock.now();
    _playCuesUpTo(now);
    setState(() {});
    if (_run.stateAt(now).isDone) _ticker?.cancel();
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

  /// Gives [command] to the run now, with the cues it causes.
  void _command(RunCommand command) {
    final now = _services.clock.now();
    _playCuesUpTo(now);
    _play(_run.perform(command, now));
    setState(() {});
    if (_run.stateAt(now).isDone) _ticker?.cancel();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = _run.stateAt(_services.clock.now());
    if (state.isDone) return EndView(workout: widget.workout, state: state);
    return _RunView(
      workout: widget.workout,
      state: state,
      onCommand: _command,
      onStop: _stop,
    );
  }

  /// Abandons the run: no more cues or updates, even while the screen is
  /// still animating away.
  void _stop() {
    _ticker?.cancel();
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
    required this.onCommand,
    required this.onStop,
  });

  final Workout workout;
  final RunState state;
  final ValueChanged<RunCommand> onCommand;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final bg = phaseColour(state.phase);
    final fg = textColourOn(bg);
    final band = Color.lerp(bg, Colors.black, 0.25)!;
    TextStyle text(double size, [FontWeight weight = FontWeight.w700]) =>
        TextStyle(color: fg, fontSize: size, fontWeight: weight);

    return Scaffold(
      key: const Key('run-screen'),
      backgroundColor: bg,
      body: Column(
        children: [
          Expanded(
            // The whole area above the band is the tap target.
            child: GestureDetector(
              key: const Key('tap-target'),
              behavior: HitTestBehavior.opaque,
              onTap: state.available.contains(RunCommand.tap)
                  ? () => onCommand(RunCommand.tap)
                  : null,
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
                                'ROUND',
                                style: text(16).copyWith(letterSpacing: 2),
                              ),
                              Flexible(
                                child: FittedBox(
                                  child: Text(
                                    '${state.round}',
                                    style: text(160, FontWeight.w900),
                                  ),
                                ),
                              ),
                              if (state.totalRounds case final total?)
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
                              if (_tapHint(workout.params, state)
                                  case final hint?)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Text(
                                    hint,
                                    style: text(
                                      13,
                                    ).copyWith(letterSpacing: 1.5),
                                  ),
                                ),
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
            state: state,
            colour: band,
            textColour: fg,
            onCommand: onCommand,
          ),
        ],
      ),
    );
  }
}

/// The darker band along the bottom: large full-width buttons for the
/// commands available now, or the Workout name when there are none.
class _ActionBand extends StatelessWidget {
  const _ActionBand({
    required this.workout,
    required this.state,
    required this.colour,
    required this.textColour,
    required this.onCommand,
  });

  final Workout workout;
  final RunState state;
  final Color colour;
  final Color textColour;
  final ValueChanged<RunCommand> onCommand;

  /// The band's buttons, in the order they are shown.
  static const _buttons = [
    (RunCommand.undo, 'UNDO'),
    (RunCommand.skipRest, 'SKIP REST'),
    (RunCommand.finish, 'FINISH'),
  ];

  @override
  Widget build(BuildContext context) {
    final buttons = [
      for (final (command, label) in _buttons)
        if (state.available.contains(command)) (command, label),
    ];
    return ColoredBox(
      color: colour,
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
                        color: textColour,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : Row(
                    children: [
                      for (final (command, label) in buttons)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(64),
                                backgroundColor: textColour.withValues(
                                  alpha: 0.15,
                                ),
                                foregroundColor: textColour,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () => onCommand(command),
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

/// What tapping the screen does, while it does something.
String? _tapHint(WorkoutParams params, RunState state) {
  if (!state.available.contains(RunCommand.tap)) return null;
  return switch (params) {
    RoundsParams() => 'TAP ANYWHERE WHEN ROUND IS DONE',
    _ => null,
  };
}

String _phaseLabel(RunPhase phase) => switch (phase) {
  RunPhase.getReady => 'GET READY',
  RunPhase.work => 'WORK',
  RunPhase.rest => 'REST',
  RunPhase.done => 'DONE',
};
