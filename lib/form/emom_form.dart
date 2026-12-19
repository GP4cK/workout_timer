import 'package:flutter/material.dart';

import '../workout/workout.dart';
import 'form_intent.dart';
import 'number_field.dart';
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

  late final _minutes = TextEditingController(
    text: '${widget.intent.initialParams(_defaults).minutes}',
  );
  late final _details = widget.intent.initialNameAndNotes(_defaults);

  @override
  void dispose() {
    _minutes.dispose();
    _details.dispose();
    super.dispose();
  }

  /// The parameters as entered, or null while the minutes are invalid.
  EmomParams? get _params => switch (atLeastOne(_minutes.text)) {
    null => null,
    final minutes => EmomParams(minutes: minutes),
  };

  void _changed(String _) => _details.parametersChanged(_params?.automaticName);

  @override
  Widget build(BuildContext context) {
    return WorkoutForm(
      intent: widget.intent,
      defaults: _defaults,
      details: _details,
      params: () => _params,
      fields: [
        NumberField(
          controller: _minutes,
          label: 'Minutes',
          onChanged: _changed,
        ),
      ],
    );
  }
}
