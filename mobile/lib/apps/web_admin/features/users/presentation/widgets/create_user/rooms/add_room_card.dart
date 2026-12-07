import 'package:flutter/material.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/rooms/dotted_border.dart';

class AddRoomCard extends StatefulWidget {
  final VoidCallback onTap;
  const AddRoomCard({super.key, required this.onTap});

  @override
  State<AddRoomCard> createState() => _AddRoomCardState();
}

class _AddRoomCardState extends State<AddRoomCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _isHovered
                    ? scheme.primary.withValues(alpha: 0.5)
                    : scheme.outlineVariant,
                width: 2,
                strokeAlign: BorderSide.strokeAlignInside,
              ),
              gradient: _isHovered
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        scheme.primary.withValues(alpha: 0.05),
                        scheme.primary.withValues(alpha: 0.02),
                      ],
                    )
                  : null,
            ),
            child: DottedBorderContainer(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: _isHovered
                            ? LinearGradient(
                                colors: [
                                  scheme.primary.withValues(alpha: 0.15),
                                  scheme.primary.withValues(alpha: 0.08),
                                ],
                              )
                            : null,
                        color: _isHovered
                            ? null
                            : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        color: _isHovered ? scheme.primary : scheme.outline,
                        size: _isHovered ? 32 : 28,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Add Room',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: _isHovered ? scheme.primary : scheme.outline,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
