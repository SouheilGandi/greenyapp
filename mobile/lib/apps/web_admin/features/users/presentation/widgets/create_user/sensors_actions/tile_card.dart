import 'package:flutter/material.dart';

class TileCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final Color accent;
  const TileCard({
    super.key,
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      width: 220,
      height: 120,
      decoration: BoxDecoration(
        color:
            selected
                ? Colors
                    .white //scheme.primaryContainer.withValues(alpha: .25)
                : Colors
                    .white70, //scheme.surfaceContainerHighest.withValues(alpha: .4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? accent : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
        boxShadow: kElevationToShadow[1],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 28, color: accent),
                  const Spacer(),
                  Icon(
                    selected ? Icons.remove : Icons.add,
                    size: 20,
                    color: scheme.outline,
                  ),
                ],
              ),
              const Spacer(),
              Text(title, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
