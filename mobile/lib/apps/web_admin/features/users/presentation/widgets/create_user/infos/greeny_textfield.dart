import 'package:flutter/material.dart';

class GreenyField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData? prefixIcon;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool readOnly;
  final bool forceGreyWhenReadOnly;
  final String? errorText;

  const GreenyField({
    super.key,
    required this.controller,
    required this.label,
    this.prefixIcon,
    this.suffix,
    this.keyboardType,
    this.obscureText = false,
    this.readOnly = false,
    this.forceGreyWhenReadOnly = false,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    final scheme = Theme.of(context).colorScheme;

    final baseBorder = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: scheme.outlineVariant),
    );
    final focusedBorder = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: scheme.primary, width: 2),
    );

    final fill =
        forceGreyWhenReadOnly && readOnly
            ? scheme.surfaceContainerHighest
            : scheme.surface.withValues(alpha: .6);

    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 20) : null,
        suffixIcon: suffix,
        isDense: true,
        filled: true,
        fillColor: fill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: baseBorder,
        enabledBorder: baseBorder,
        focusedBorder: focusedBorder,
        disabledBorder: baseBorder,
      ),
    );
  }
}
