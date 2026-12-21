import 'dart:async';

import 'package:flutter/material.dart';

import '../app.dart';
import '../confirm.dart';
import '../format.dart';
import '../workout/workout.dart';
import '../workout/workout_type_display.dart';
import 'big_clock.dart';
import 'end_view.dart';
import 'phase_colours.dart';
import 'workout_run.dart';

/// Previews a Workout full-screen, then runs it when the athlete starts.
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
  WorkoutRun? _run;
  Timer? _ticker;

  /// The instant up to which cues have been played.
  late DateTime _cuesPlayedUpTo;

  @override
  void initState() {
    super.initState();
    _services = AppServices.of(context);
  }

  WorkoutRun _newRun(DateTime now) => WorkoutRun(
    workout: widget.workout,
    startedAt: now,
    getReady: widget.getReady,
  );

  void _start() {
    if (_run != null) return;
    final now = _services.clock.now();
    setState(() => _run = _newRun(now));
    _cuesPlayedUpTo = now;
    unawaited(_services.keepAlive.start());
    _ticker = Timer.periodic(_refresh, (_) => _tick());
  }

  void _tick() {
    final now = _services.clock.now();
    _playCuesUpTo(now);
    setState(() {});
    if (_run!.stateAt(now).isDone) _endRun();
  }

  /// No more cues or updates, and the phone returns to normal.
  void _endRun() {
    if (_ticker == null) return;
    _ticker!.cancel();
    _ticker = null;
    unawaited(_services.keepAlive.stop());
  }

  void _playCuesUpTo(DateTime now) {
    if (!now.isAfter(_cuesPlayedUpTo)) return;
    _play(_run!.cuesBetween(_cuesPlayedUpTo, now));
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
    final now = _services.clock.now();
    // Before Start, show the initial state at elapsed time zero without
    // retaining a run, scheduling ticks or playing cues.
    final state = (_run ?? _newRun(now)).stateAt(now);
    if (state.isDone) return EndView(workout: widget.workout, state: state);
    return _RunView(
      workout: widget.workout,
      state: state,
      onAction: _act,
      onStop: _stop,
      onStart: _run == null ? _start : null,
    );
  }

  /// Passes the athlete's command to the run, then shows its effect, and
  /// plays the cues it causes, at once.
  void _act(RunAction action) {
    final run = _run;
    if (run == null) return;
    final now = _services.clock.now();
    _playCuesUpTo(now);
    _play(run.act(action, now));
    setState(() {});
    if (run.stateAt(now).isDone) _endRun();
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
    required this.onStart,
  });

  final Workout workout;
  final RunState state;
  final ValueChanged<RunAction> onAction;
  final VoidCallback onStop;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final bg = phaseColour(state.phase);
    final fg = textColourOn(bg);
    final display = WorkoutTypeDisplay.of(workout.params);
    final isReady = onStart != null;
    final canTap = !isReady && state.actions.contains(RunAction.tap);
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
                          isReady ? 'READY' : _phaseLabel(state.phase),
                          style: text(24, FontWeight.w900),
                        ),
                        if (isReady)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 48),
                            child: Text(
                              workout.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text(16),
                            ),
                          ),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                display.counterLabel,
                                style: text(16).copyWith(letterSpacing: 2),
                              ),
                              Flexible(
                                child: FittedBox(
                                  child: Text(
                                    display.counterShowsRoundsDone
                                        ? '${state.roundsDone}'
                                        : '${state.round}',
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
                              // Only Workout Types whose Rounds the athlete
                              // counts have Round times.
                              if (state.lastRoundTime case final last?)
                                Text(
                                  'Last Round ${formatElapsed(last)}',
                                  style: text(20),
                                ),
                              if ((canTap, display.tapHint) case (
                                true,
                                final hint?,
                              ))
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    hint,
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
                        tooltip: isReady ? 'Close' : 'Stop',
                        icon: Icon(
                          Icons.close,
                          color: fg.withValues(alpha: 0.7),
                        ),
                        onPressed: isReady
                            ? onStop
                            : () => _confirmStop(context, onStop),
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
            onStart: onStart,
            background: Color.lerp(bg, Colors.black, 0.25)!,
            foreground: fg,
          ),
        ],
      ),
    );
  }
}

/// The darker band along the bottom: large full-width buttons for the
/// commands available right now, or the Workout name when there are none.
class _ActionBand extends StatelessWidget {
  const _ActionBand({
    required this.workout,
    required this.actions,
    required this.onAction,
    required this.onStart,
    required this.background,
    required this.foreground,
  });

  final Workout workout;
  final Set<RunAction> actions;
  final ValueChanged<RunAction> onAction;
  final VoidCallback? onStart;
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
            child: onStart != null
                ? FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: foreground,
                      foregroundColor: background,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: onStart,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text(
                      'START',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  )
                : buttons.isEmpty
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
  final stop = await confirm(
    context,
    title: 'Stop the Workout?',
    confirmLabel: 'Stop',
  );
  if (stop && context.mounted) onStop();
}

String _phaseLabel(RunPhase phase) => switch (phase) {
  RunPhase.getReady => 'GET READY',
  RunPhase.work => 'WORK',
  RunPhase.rest => 'REST',
  RunPhase.done => 'DONE',
};
