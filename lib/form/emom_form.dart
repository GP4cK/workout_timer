import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../workout/workout.dart';

/// Creates an EMOM. Pops with the saved Workout.
class EmomForm extends StatefulWidget {
  const EmomForm({super.key});

  @override
  State<EmomForm> createState() => _EmomFormState();
}

class _EmomFormState extends State<EmomForm> {
  final _formKey = GlobalKey<FormState>();
  late final _minutes = TextEditingController(
    text: '${const EmomParams().minutes}',
  );

  @override
  void dispose() {
    _minutes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final services = AppServices.of(context);
    final workout = Workout.create(
      id: newWorkoutId(services.clock.now()),
      params: EmomParams(minutes: _atLeastOne(_minutes.text)!),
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
            TextFormField(
              controller: _minutes,
              decoration: const InputDecoration(labelText: 'Minutes'),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (text) =>
                  _atLeastOne(text ?? '') == null ? 'Must be at least 1' : null,
            ),
            const SizedBox(height: 24),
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
