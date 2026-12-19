import 'package:flutter/material.dart';

/// The name and Notes of a Workout being created or edited. While the athlete
/// hasn't typed their own name, it follows the automatic name of the
/// parameters.
class NameAndNotesController {
  NameAndNotesController({
    required String name,
    bool hasAutomaticName = true,
    String notes = '',
  }) : name = TextEditingController(text: name),
       notes = TextEditingController(text: notes),
       _hasAutomaticName = hasAutomaticName;

  final TextEditingController name;
  final TextEditingController notes;
  bool _hasAutomaticName;

  /// Whether the name is still the automatic one.
  bool get hasAutomaticName => _hasAutomaticName;

  /// Call whenever the parameters change; [automaticName] is null while they
  /// are invalid, which leaves the name as it is.
  void parametersChanged(String? automaticName) {
    if (_hasAutomaticName && automaticName != null) name.text = automaticName;
  }

  /// Call when the athlete edits the name: their own name sticks from now on,
  /// unless they clear it, which goes back to the automatic name.
  void nameEdited(String text) => _hasAutomaticName = text.trim().isEmpty;

  /// The name to save, given the parameters' [automaticName].
  String nameToSave(String automaticName) =>
      _hasAutomaticName ? automaticName : name.text.trim();

  /// The Notes to save, without surrounding blank space.
  String get notesToSave => notes.text.trim();

  void dispose() {
    name.dispose();
    notes.dispose();
  }
}

/// The name field of the Workout form.
class WorkoutNameField extends StatelessWidget {
  const WorkoutNameField({super.key, required this.controller});

  final NameAndNotesController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller.name,
        decoration: const InputDecoration(labelText: 'Name'),
        textCapitalization: TextCapitalization.sentences,
        onChanged: controller.nameEdited,
      ),
    );
  }
}

/// The optional, multi-line Notes field of the Workout form.
class WorkoutNotesField extends StatelessWidget {
  const WorkoutNotesField({super.key, required this.controller});

  final NameAndNotesController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller.notes,
        decoration: const InputDecoration(
          labelText: 'Notes',
          hintText: 'Exercises, reps, weight, progressions',
          alignLabelWithHint: true,
        ),
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        minLines: 3,
        maxLines: null,
      ),
    );
  }
}
