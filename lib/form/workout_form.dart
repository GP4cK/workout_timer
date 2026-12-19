import 'package:flutter/material.dart';

import '../app.dart';
import '../workout/workout.dart';
import '../workout/workout_type_display.dart';
import 'form_intent.dart';
import 'name_and_notes.dart';

/// What every Workout Type's form shares: the title, the name field, the
/// type's own [fields], the Notes field and Save.
///
/// Save validates the form, saves the Workout as [intent] decides and pops
/// with it.
class WorkoutForm extends StatefulWidget {
  const WorkoutForm({
    super.key,
    required this.intent,
    required this.defaults,
    required this.details,
    required this.params,
    required this.fields,
  });

  final WorkoutFormIntent intent;

  /// The Workout Type's default parameters, which name it in the title.
  final WorkoutParams defaults;
  final NameAndNotesController details;

  /// The parameters as entered; only read once the form is valid.
  final WorkoutParams? Function() params;
  final List<Widget> fields;

  @override
  State<WorkoutForm> createState() => _WorkoutFormState();
}

class _WorkoutFormState extends State<WorkoutForm> {
  final _formKey = GlobalKey<FormState>();

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final services = AppServices.of(context);
    final workout = widget.intent.toSave(
      params: widget.params()!,
      details: widget.details,
      now: services.clock.now(),
    );
    await services.store.save(workout);
    if (mounted) Navigator.of(context).pop(workout);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.intent.title(WorkoutTypeDisplay.of(widget.defaults).label),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            WorkoutNameField(controller: widget.details),
            ...widget.fields,
            WorkoutNotesField(controller: widget.details),
            const SizedBox(height: 8),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
