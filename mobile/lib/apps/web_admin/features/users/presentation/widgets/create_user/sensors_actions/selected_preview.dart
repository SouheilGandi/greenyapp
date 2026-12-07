import 'package:flutter/material.dart';

class SelectedPreview extends StatelessWidget {
  final bool isActions;
  final Set<String> items;
  final String Function(String) labelOf;
  final IconData Function(String) iconOf;
  final ValueChanged<String> onRemove;
  const SelectedPreview({
    super.key,
    required this.isActions,
    required this.items,
    required this.labelOf,
    required this.iconOf,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          'Nothing selected yet.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: scheme.outline),
        ),
      );
    }
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children:
          items.map((id) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOut,
              width: 220,
              height: 120,
              decoration: BoxDecoration(
                color: const Color.fromARGB(
                  255,
                  63,
                  229,
                  146,
                ), //scheme.surfaceContainerHighest.withValues(alpha: .35),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: scheme.outlineVariant),
                boxShadow: kElevationToShadow[1],
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onRemove(id),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            iconOf(id),
                            size: 28,
                            color:
                                isActions
                                    ? Colors.white
                                    : Colors
                                        .white, //scheme.tertiary : scheme.primary,
                          ),
                          const Spacer(),
                          Icon(Icons.remove, size: 20, color: Colors.red),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        labelOf(id),
                        style: TextStyle(
                          color: Colors.black,
                        ), // Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }
}
