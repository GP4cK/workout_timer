import 'package:flutter/material.dart';

import '../format.dart';
import '../workout/workout.dart';
import '../workout/workout_type_display.dart';
import 'phase_colours.dart';
import 'workout_run.dart';

/// The summary shown when a run reaches done. Closing it returns Home.
class EndView extends StatelessWidget {
  const EndView({super.key, required this.workout, required this.state});

  final Workout workout;
  final RunState state;

  @override
  Widget build(BuildContext context) {
    final fg = textColourOn(endScreenColour);
    TextStyle text(double size, [FontWeight weight = FontWeight.w600]) =>
        TextStyle(color: fg, fontSize: size, fontWeight: weight);

    return Scaffold(
      backgroundColor: endScreenColour,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(workout.name, style: text(20)),
              const SizedBox(height: 32),
              Text('Total time', style: text(18, FontWeight.w400)),
              Text(
                formatElapsed(state.totalElapsed),
                style: text(72, FontWeight.w800),
              ),
              const SizedBox(height: 16),
              Text('Rounds completed', style: text(18, FontWeight.w400)),
              Text('${state.roundsDone}', style: text(72, FontWeight.w800)),
              const SizedBox(height: 16),
              Expanded(
                child: WorkoutTypeDisplay.of(workout.params).listsRoundTimes
                    ? _RoundTimes(state.roundTimes, style: text(20))
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 64,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Each Round's time, in order, so the athlete can see if they slowed down.
class _RoundTimes extends StatelessWidget {
  const _RoundTimes(this.times, {required this.style});

  final List<Duration> times;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        for (final (i, time) in times.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(child: Text('Round ${i + 1}', style: style)),
                Text(
                  formatElapsed(time),
                  style: style.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
