import 'package:flutter/material.dart';

/// The name of a Workout being created or edited. While the athlete hasn't
/// typed their own name, it follows the automatic name of the parameters.
class NameAndNotesController {
  NameAndNotesController({required String name, bool hasAutomaticName = true})
    : name = TextEditingController(text: name),
      _hasAutomaticName = hasAutomaticName;

  final TextEditingController name;
  bool _hasAutomaticName;

  /// Whether the name is still the automatic one.
  bool get hasAutomaticName => _hasAutomaticName;

  /// Call whenever the parameters change; [automaticName] is null while they
  /// are invalid, which leaves the name as it is.
  void parametersChanged(String? automaticName) {
    if (_hasAutomaticName && automaticName != null) name.text = automaticName;
  }

  /// Call when the athlete edits the name: their own name sticks from now on.
  void nameEdited(String text) => _hasAutomaticName = false;

  void dispose() {
    name.dispose();
  }
}

/// The name field of the Workout form.
class NameAndNotesFields extends StatelessWidget {
  const NameAndNotesFields({super.key, required this.controller});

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
