import 'package:flutter/material.dart';

import '../workout/workout.dart';
import 'form_intent.dart';
import 'number_field.dart';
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

  late final _minutes = TextEditingController(
    text: '${widget.intent.initialParams(_defaults).duration.inMinutes}',
  );
  late final _details = widget.intent.initialNameAndNotes(_defaults);

  @override
  void dispose() {
    _minutes.dispose();
    _details.dispose();
    super.dispose();
  }

  /// The parameters as entered, or null while the duration is invalid.
  AmrapParams? get _params => switch (atLeastOne(_minutes.text)) {
    null => null,
    final minutes => AmrapParams(duration: Duration(minutes: minutes)),
  };

  void _changed(String _) => _details.parametersChanged(_params?.automaticName);

  @override
  Widget build(BuildContext context) {
    return WorkoutForm(
      intent: widget.intent,
      workoutType: 'AMRAP',
      details: _details,
      params: () => _params,
      fields: [
        NumberField(
          controller: _minutes,
          label: 'Duration (min)',
          onChanged: _changed,
        ),
      ],
    );
  }
}
