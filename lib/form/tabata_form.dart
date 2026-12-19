import 'package:flutter/material.dart';

import '../format.dart';
import '../workout/workout.dart';
import 'form_intent.dart';
import 'wheel_field.dart';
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

  late var _params = widget.intent.initialParams(_defaults);
  late final _details = widget.intent.initialNameAndNotes(_defaults);

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  void _changed({Duration? work, Duration? rest, int? rounds}) {
    final params = TabataParams(
      work: work ?? _params.work,
      rest: rest ?? _params.rest,
      rounds: rounds ?? _params.rounds,
    );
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
          label: 'Work',
          value: _params.work,
          onChanged: (work) => _changed(work: work),
        ),
        SecondsField(
          label: 'Rest',
          value: _params.rest,
          onChanged: (rest) => _changed(rest: rest),
        ),
        CountField(
          label: 'Rounds',
          value: _params.rounds,
          onChanged: (rounds) => _changed(rounds: rounds),
        ),
        Text(
          'Total time ${formatElapsed(_params.totalTime)}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
