import 'package:flutter/material.dart';

import '../app.dart';
import '../workout/workout.dart';
import 'form_intent.dart';
import 'name_and_notes.dart';
import 'number_field.dart';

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

  final _formKey = GlobalKey<FormState>();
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final services = AppServices.of(context);
    final workout = widget.intent.toSave(
      params: _params!,
      details: _details,
      now: services.clock.now(),
    );
    await services.store.save(workout);
    if (mounted) Navigator.of(context).pop(workout);
  }

  void _changed(String _) => _details.parametersChanged(_params?.automaticName);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.intent.title('Rounds'))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            WorkoutNameField(controller: _details),
            NumberField(
              controller: _rest,
              label: 'Rest (s)',
              onChanged: _changed,
            ),
            NumberField(
              controller: _target,
              label: 'Target Rounds (optional)',
              helperText: 'Leave empty to keep going until you Finish',
              onChanged: _changed,
              optional: true,
            ),
            WorkoutNotesField(controller: _details),
            const SizedBox(height: 8),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
