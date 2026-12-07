import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String label;
  final bool readOnly;
  final TextInputType? keyboardType;
  final String? initialValue;
  final String? Function(String?)? validator;
  final Widget? prefix;

  const CustomTextField({
    super.key,
    this.controller,
    required this.label,
    this.readOnly = false,
    this.keyboardType,
    this.initialValue,
    this.validator,
    this.prefix,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      readOnly: readOnly,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        isDense: true,
        prefixIcon: prefix,
        fillColor: readOnly ? Colors.grey[200] : null,
        filled: readOnly,
      ),
    );
  }
}
