import 'package:flutter/material.dart';

import '../app.dart';
import '../workout/workout.dart';
import 'name_and_notes.dart';
import 'number_field.dart';

/// Creates an AMRAP. Pops with the saved Workout.
class AmrapForm extends StatefulWidget {
  const AmrapForm({super.key});

  @override
  State<AmrapForm> createState() => _AmrapFormState();
}

class _AmrapFormState extends State<AmrapForm> {
  static const _defaults = AmrapParams();

  final _formKey = GlobalKey<FormState>();
  late final _minutes = TextEditingController(
    text: '${_defaults.duration.inMinutes}',
  );
  late final _details = NameAndNotesController(name: _defaults.automaticName);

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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final services = AppServices.of(context);
    final params = _params!;
    final workout = Workout(
      id: newWorkoutId(services.clock.now()),
      name: _details.nameToSave(params.automaticName),
      hasAutomaticName: _details.hasAutomaticName,
      notes: _details.notesToSave,
      params: params,
    );
    await services.store.save(workout);
    if (mounted) Navigator.of(context).pop(workout);
  }

  void _changed(String _) =>
      _details.parametersChanged(_params?.automaticName);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AMRAP')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            WorkoutNameField(controller: _details),
            NumberField(
              controller: _minutes,
              label: 'Duration (min)',
              onChanged: _changed,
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
