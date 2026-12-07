import 'package:flutter/material.dart';
import 'package:flutter_intl_phone_field/flutter_intl_phone_field.dart';

class PhoneField extends StatefulWidget {
  final String? initialE164;
  final void Function(String? e164) onChangedE164;

  const PhoneField({
    super.key,
    required this.initialE164,
    required this.onChangedE164,
  });

  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<PhoneField> {
  String? _currentE164;

  @override
  Widget build(BuildContext context) {
    return IntlPhoneField(
      initialValue: widget.initialE164,
      decoration: const InputDecoration(
        labelText: 'Phone number',
        isDense: true,
        filled: true,
      ),
      dropdownIconPosition: IconPosition.trailing,
      flagsButtonPadding: const EdgeInsets.only(left: 8),
      showCountryFlag: true,
      languageCode: 'TN',
      invalidMessage: 'Invalid phone number',
      onChanged: (phone) {
        _currentE164 = phone.completeNumber;
        widget.onChangedE164(_currentE164);
      },
      onCountryChanged: (_) {
        widget.onChangedE164(_currentE164);
      },
    );
  }
}
