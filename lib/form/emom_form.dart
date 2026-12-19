import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../workout/workout.dart';
import 'name_and_notes.dart';

/// Creates an EMOM. Pops with the saved Workout.
class EmomForm extends StatefulWidget {
  const EmomForm({super.key});

  @override
  State<EmomForm> createState() => _EmomFormState();
}

class _EmomFormState extends State<EmomForm> {
  static const _defaults = EmomParams();

  final _formKey = GlobalKey<FormState>();
  late final _minutes = TextEditingController(text: '${_defaults.minutes}');
  late final _details = NameAndNotesController(name: _defaults.automaticName);

  @override
  void dispose() {
    _minutes.dispose();
    _details.dispose();
    super.dispose();
  }

  /// The parameters as entered, or null while the minutes are invalid.
  EmomParams? get _params => switch (_atLeastOne(_minutes.text)) {
    null => null,
    final minutes => EmomParams(minutes: minutes),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('EMOM')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            WorkoutNameField(controller: _details),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextFormField(
                controller: _minutes,
                decoration: const InputDecoration(labelText: 'Minutes'),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) =>
                    _details.parametersChanged(_params?.automaticName),
                validator: (text) => _atLeastOne(text ?? '') == null
                    ? 'Must be at least 1'
                    : null,
              ),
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

int? _atLeastOne(String text) {
  final n = int.tryParse(text);
  return n != null && n >= 1 ? n : null;
}
