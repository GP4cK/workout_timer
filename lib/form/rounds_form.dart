import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
    final target = _targetOf(_target.text);
    if (rest == null || target is _InvalidTarget) return null;
    return RoundsParams(
      rest: Duration(seconds: rest),
      targetRounds: (target as _Target).rounds,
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
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextFormField(
                controller: _target,
                decoration: const InputDecoration(
                  labelText: 'Target Rounds (optional)',
                  helperText: 'Leave empty to keep going until you Finish',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: _changed,
                validator: (text) => _targetOf(text ?? '') is _InvalidTarget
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

/// The target as entered: a number of Rounds, none, or invalid.
sealed class _TargetEntry {}

class _Target extends _TargetEntry {
  _Target(this.rounds);

  /// Null when open-ended.
  final int? rounds;
}

class _InvalidTarget extends _TargetEntry {}

_TargetEntry _targetOf(String text) {
  if (text.trim().isEmpty) return _Target(null);
  return switch (atLeastOne(text)) {
    null => _InvalidTarget(),
    final rounds => _Target(rounds),
  };
}
