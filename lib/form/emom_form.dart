import 'package:flutter/material.dart';

import '../workout/workout.dart';
import 'form_intent.dart';
import 'wheel_field.dart';
import 'workout_form.dart';

/// Creates, edits or duplicates an EMOM, depending on [intent]. Pops with
/// the saved Workout.
class EmomForm extends StatefulWidget {
  const EmomForm({super.key, this.intent = const CreateWorkout()});

  final WorkoutFormIntent intent;

  @override
  State<EmomForm> createState() => _EmomFormState();
}

class _EmomFormState extends State<EmomForm> {
  static const _defaults = EmomParams();

  late var _params = widget.intent.initialParams(_defaults);
  late final _details = widget.intent.initialNameAndNotes(_defaults);

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  void _changed(EmomParams params) {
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
          label: 'Minutes',
          value: _params.minutes,
          onChanged: (minutes) => _changed(EmomParams(minutes: minutes!)),
        ),
      ],
    );
  }
}
