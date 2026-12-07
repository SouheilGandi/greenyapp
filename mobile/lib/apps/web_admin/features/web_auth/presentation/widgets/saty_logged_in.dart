import 'package:flutter/material.dart';

class StayLoggedIn extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  const StayLoggedIn({super.key, required this.value, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Checkbox(
            value: value,
            onChanged: onChanged == null ? null : (v) => onChanged!(v ?? value),
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 6),
          const Text('Stay logged in'),
        ],
      ),
    );
  }
}
