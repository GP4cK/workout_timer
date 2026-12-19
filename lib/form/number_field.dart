import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A whole-number form field that must be at least 1, or may be left empty
/// when [optional].
class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.controller,
    required this.label,
    this.helperText,
    this.onChanged,
    this.optional = false,
  });

  final TextEditingController controller;
  final String label;
  final String? helperText;
  final ValueChanged<String>? onChanged;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label, helperText: helperText),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: onChanged,
        validator: (text) =>
            (optional && (text ?? '').isEmpty) || atLeastOne(text ?? '') != null
            ? null
            : 'Must be at least 1',
      ),
    );
  }
}

/// [text] as a whole number, or null unless it is at least 1.
int? atLeastOne(String text) {
  final n = int.tryParse(text);
  return n != null && n >= 1 ? n : null;
}
