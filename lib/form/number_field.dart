import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A whole-number field of the Workout form that must be at least 1.
class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.controller,
    required this.label,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final ValueChanged<String> onChanged;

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
        validator: (text) =>
            atLeastOne(text ?? '') == null ? 'Must be at least 1' : null,
      ),
    );
  }
}

/// [text] as a whole number, or null unless it is at least 1.
int? atLeastOne(String text) {
  final n = int.tryParse(text);
  return n != null && n >= 1 ? n : null;
}
