import 'package:flutter/material.dart';

import '../workout/workout.dart';
import 'form_intent.dart';
import 'wheel_field.dart';
import 'workout_form.dart';

/// Creates, edits or duplicates a Rounds Workout, depending on [intent].
/// Pops with the saved Workout.
class RoundsForm extends StatefulWidget {
  const RoundsForm({super.key, this.intent = const CreateWorkout()});

  final WorkoutFormIntent intent;

  @override
  State<RoundsForm> createState() => _RoundsFormState();
}

class _RoundsFormState extends State<RoundsForm> {
  static const _defaults = RoundsParams();

  late var _params = widget.intent.initialParams(_defaults);
  late final _details = widget.intent.initialNameAndNotes(_defaults);

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  void _changed(RoundsParams params) {
    setState(() => _params = params);
    _details.parametersChanged(params.automaticName);
  }

  @override
  Widget build(BuildContext context) {
    return WorkoutForm(
      intent: widget.intent,
      defaults: _defaults,
      details: _details,
      params: () => _params,
      fields: [
        SecondsField(
          label: 'Rest',
          value: _params.rest,
          onChanged: (rest) => _changed(
            RoundsParams(rest: rest, targetRounds: _params.targetRounds),
          ),
        ),
        CountField(
          label: 'Target Rounds',
          value: _params.targetRounds,
          noneLabel: 'Open-ended',
          helperText: 'Open-ended keeps going until you Finish',
          onChanged: (target) =>
              _changed(RoundsParams(rest: _params.rest, targetRounds: target)),
        ),
      ],
    );
  }
}
