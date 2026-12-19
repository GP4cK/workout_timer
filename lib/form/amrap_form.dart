import 'package:flutter/material.dart';

import '../app.dart';
import '../workout/workout.dart';
import 'form_intent.dart';
import 'name_and_notes.dart';
import 'number_field.dart';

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

  final _formKey = GlobalKey<FormState>();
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
      appBar: AppBar(title: Text(widget.intent.title('AMRAP'))),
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
