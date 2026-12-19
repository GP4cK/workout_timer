import 'package:flutter/material.dart';

import '../workout/workout.dart';
import 'form_intent.dart';
import 'number_field.dart';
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

  late final _initial = widget.intent.initialParams(_defaults);
  late final _rest = TextEditingController(text: '${_initial.rest.inSeconds}');
  late final _target = TextEditingController(
    text: _initial.targetRounds?.toString() ?? '',
  );
  late final _details = widget.intent.initialNameAndNotes(_defaults);

  @override
  void dispose() {
    _rest.dispose();
    _target.dispose();
    _details.dispose();
    super.dispose();
  }

  /// The parameters as entered, or null while any field is invalid.
  RoundsParams? get _params {
    final rest = atLeastOne(_rest.text);
    // An empty target means open-ended.
    final target = atLeastOne(_target.text);
    if (rest == null || (_target.text.isNotEmpty && target == null)) {
      return null;
    }
    return RoundsParams(
      rest: Duration(seconds: rest),
      targetRounds: target,
    );
  }

  void _changed(String _) => _details.parametersChanged(_params?.automaticName);

  @override
  Widget build(BuildContext context) {
    return WorkoutForm(
      intent: widget.intent,
      workoutType: 'Rounds',
      details: _details,
      params: () => _params,
      fields: [
        NumberField(controller: _rest, label: 'Rest (s)', onChanged: _changed),
        NumberField(
          controller: _target,
          label: 'Target Rounds (optional)',
          helperText: 'Leave empty to keep going until you Finish',
          onChanged: _changed,
          optional: true,
        ),
      ],
    );
  }
}
