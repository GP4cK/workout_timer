import 'package:flutter/material.dart';

import '../format.dart';
import '../workout/workout.dart';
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
              const Spacer(),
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
