import 'package:flutter/material.dart';

class RoomSelector extends StatelessWidget {
  final int count;
  final int value;
  final ValueChanged<int> onChanged;
  const RoomSelector({
    super.key,
    required this.count,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final items = List.generate(count, (i) => i);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButton<int>(
        value: value,
        underline: const SizedBox.shrink(),
        onChanged: (v) => v == null ? null : onChanged(v),
        items:
            items
                .map(
                  (i) => DropdownMenuItem(
                    value: i,
                    child: Row(
                      children: [
                        const Icon(Icons.home_outlined, size: 18),
                        const SizedBox(width: 6),
                        Text('Room ${i + 1}'),
                      ],
                    ),
                  ),
                )
                .toList(),
      ),
    );
  }
}
