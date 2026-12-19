import 'package:flutter/material.dart';

import '../workout/workout.dart';
import 'form_intent.dart';
import 'wheel_field.dart';
import 'workout_form.dart';

/// Creates, edits or duplicates an AMRAP, depending on [intent]. Pops with
/// the saved Workout.
class AmrapForm extends StatefulWidget {
  const AmrapForm({super.key, this.intent = const CreateWorkout()});

  final WorkoutFormIntent intent;

  @override
  State<AmrapForm> createState() => _AmrapFormState();
}

class _AmrapFormState extends State<AmrapForm> {
  static const _defaults = AmrapParams();

  /// The longest AMRAP the Duration wheel offers, in minutes.
  static const _maxMinutes = 60;

  late var _params = widget.intent.initialParams(_defaults);
  late final _details = widget.intent.initialNameAndNotes(_defaults);

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  void _changed(AmrapParams params) {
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
        CountField(
          label: 'Duration',
          value: _params.duration.inMinutes,
          max: _maxMinutes,
          unit: 'min',
          onChanged: (minutes) =>
              _changed(AmrapParams(duration: Duration(minutes: minutes!))),
        ),
      ],
    );
  }
}
