import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../workout/workout.dart';
import 'name_and_notes.dart';

/// Creates a Rounds Workout. Pops with the saved Workout.
class RoundsForm extends StatefulWidget {
  const RoundsForm({super.key});

  @override
  State<RoundsForm> createState() => _RoundsFormState();
}

class _RoundsFormState extends State<RoundsForm> {
  static const _defaults = RoundsParams();

  final _formKey = GlobalKey<FormState>();
  late final _rest = TextEditingController(text: '${_defaults.rest.inSeconds}');
  final _target = TextEditingController();
  late final _details = NameAndNotesController(name: _defaults.automaticName);

  @override
  void dispose() {
    _rest.dispose();
    _target.dispose();
    _details.dispose();
    super.dispose();
  }

  /// The parameters as entered, or null while any field is invalid.
  RoundsParams? get _params {
    final rest = _atLeastOne(_rest.text);
    final target = _optionalTarget(_target.text);
    if (rest == null || target == _invalid) return null;
    return RoundsParams(
      rest: Duration(seconds: rest),
      targetRounds: target,
    );
  }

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

  void _changed(String _) => _details.parametersChanged(_params?.automaticName);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rounds')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            WorkoutNameField(controller: _details),
            _NumberField(
              controller: _rest,
              label: 'Rest (s)',
              onChanged: _changed,
              validator: (text) =>
                  _atLeastOne(text) == null ? 'Must be at least 1' : null,
            ),
            _NumberField(
              controller: _target,
              label: 'Target Rounds (optional)',
              onChanged: _changed,
              validator: (text) => _optionalTarget(text) == _invalid
                  ? 'Must be at least 1'
                  : null,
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

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.onChanged,
    required this.validator,
  });

  final TextEditingController controller;
  final String label;
  final ValueChanged<String> onChanged;
  final String? Function(String text) validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: onChanged,
        validator: (text) => validator(text ?? ''),
      ),
    );
  }
}

/// Marks an entered target that isn't a valid number of Rounds.
const _invalid = -1;

int? _atLeastOne(String text) {
  final n = int.tryParse(text);
  return n != null && n >= 1 ? n : null;
}

/// The target as entered: null when blank (open-ended), [_invalid] when not
/// at least 1.
int? _optionalTarget(String text) =>
    text.trim().isEmpty ? null : _atLeastOne(text) ?? _invalid;
