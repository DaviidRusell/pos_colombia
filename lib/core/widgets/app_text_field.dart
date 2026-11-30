import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.number = false,
    this.decimal = false,
    this.keyboardType,
  });

  final String label;
  final TextEditingController controller;

  /// Solo dígitos.
  final bool number;

  /// Dígitos con coma o punto decimal (pesos a granel).
  final bool decimal;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: decimal
            ? const TextInputType.numberWithOptions(decimal: true)
            : (number ? TextInputType.number : keyboardType),
        inputFormatters: decimal
            ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))]
            : (number ? [FilteringTextInputFormatter.digitsOnly] : null),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
