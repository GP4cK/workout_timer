import 'package:flutter/material.dart';

import '../format.dart';
import '../workout/workout.dart';
import 'form_intent.dart';
import 'number_field.dart';
import 'workout_form.dart';

/// Creates, edits or duplicates a Tabata, depending on [intent]. Pops with
/// the saved Workout.
class TabataForm extends StatefulWidget {
  const TabataForm({super.key, this.intent = const CreateWorkout()});

  final WorkoutFormIntent intent;

  @override
  State<TabataForm> createState() => _TabataFormState();
}

class _TabataFormState extends State<TabataForm> {
  static const _defaults = TabataParams();

  late final _initial = widget.intent.initialParams(_defaults);
  late final _work = TextEditingController(text: '${_initial.work.inSeconds}');
  late final _rest = TextEditingController(text: '${_initial.rest.inSeconds}');
  late final _rounds = TextEditingController(text: '${_initial.rounds}');
  late final _details = widget.intent.initialNameAndNotes(_defaults);

  @override
  void dispose() {
    _work.dispose();
    _rest.dispose();
    _rounds.dispose();
    _details.dispose();
    super.dispose();
  }

  /// The parameters as entered, or null while any field is invalid.
  TabataParams? get _params {
    final work = atLeastOne(_work.text);
    final rest = atLeastOne(_rest.text);
    final rounds = atLeastOne(_rounds.text);
    if (work == null || rest == null || rounds == null) return null;
    return TabataParams(
      work: Duration(seconds: work),
      rest: Duration(seconds: rest),
      rounds: rounds,
    );
  }

  void _changed(String _) {
    setState(() {});
    _details.parametersChanged(_params?.automaticName);
  }

  @override
  Widget build(BuildContext context) {
    final params = _params;
    return WorkoutForm(
      intent: widget.intent,
      workoutType: 'Tabata',
      details: _details,
      params: () => _params,
      fields: [
        NumberField(controller: _work, label: 'Work (s)', onChanged: _changed),
        NumberField(controller: _rest, label: 'Rest (s)', onChanged: _changed),
        NumberField(controller: _rounds, label: 'Rounds', onChanged: _changed),
        Text(switch (params) {
          null => 'Total time –',
          final p => 'Total time ${formatElapsed(p.totalTime)}',
        }, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
      ],
    );
  }
}
