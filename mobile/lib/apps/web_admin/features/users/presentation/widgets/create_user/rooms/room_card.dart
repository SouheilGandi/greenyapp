import 'package:flutter/material.dart';

class RoomCard extends StatefulWidget {
  final int index;
  final TextEditingController controller;
  final String mode;
  final ValueChanged<String> onModeChanged;
  final VoidCallback onChanged;
  final VoidCallback onDelete;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final bool isFirst;
  final bool isLast;
  const RoomCard({
    super.key,
    required this.index,
    required this.controller,
    required this.mode,
    required this.onModeChanged,
    required this.onChanged,
    required this.onDelete,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.isFirst,
    required this.isLast,
  });

  @override
  State<RoomCard> createState() => _RoomCardState();
}

class _RoomCardState extends State<RoomCard> {
  String? _error;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _validate(widget.controller.text);
    widget.controller.addListener(_handleText);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleText);
    super.dispose();
  }

  void _handleText() {
    _validate(widget.controller.text);
    widget.onChanged();
  }

  void _validate(String v) {
    final t = v.trim();
    setState(() {
      if (t.isEmpty) {
        _error = 'Room name is required';
      } else if (t.length < 2) {
        _error = 'Room name is too short';
      } else {
        _error = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(16);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: radius,
          border: Border.all(
            color: _error != null ? scheme.error : scheme.outlineVariant,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered
                  ? scheme.primary.withValues(alpha: 0.15)
                  : Colors.black.withValues(alpha: 0.05),
              blurRadius: _isHovered ? 12 : 8,
              offset: Offset(0, _isHovered ? 6 : 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Gradient left accent bar
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: _error != null ? 4 : (_isHovered ? 5 : 4),
                decoration: BoxDecoration(
                  gradient: _error != null
                      ? null
                      : LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            scheme.primary.withValues(
                              alpha: _isHovered ? 1.0 : 0.5,
                            ),
                            scheme.primary.withValues(
                              alpha: _isHovered ? 0.7 : 0.3,
                            ),
                          ],
                        ),
                  color: _error != null ? scheme.error : null,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
              ),
            ),
            
            // Main content
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: _error != null
                              ? null
                              : LinearGradient(
                                  colors: [
                                    scheme.primary.withValues(alpha: 0.15),
                                    scheme.primary.withValues(alpha: 0.08),
                                  ],
                                ),
                          color: _error != null
                              ? scheme.error.withValues(alpha: 0.1)
                              : null,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.home_outlined,
                          color: _error != null ? scheme.error : scheme.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Room ${widget.index + 1}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const Spacer(),

                      // Move up/down with hover effects
                      _HoverIconButton(
                        tooltip: 'Move up',
                        onPressed: widget.isFirst ? null : widget.onMoveUp,
                        icon: Icons.arrow_upward_rounded,
                        color: scheme.outline,
                      ),
                      _HoverIconButton(
                        tooltip: 'Move down',
                        onPressed: widget.isLast ? null : widget.onMoveDown,
                        icon: Icons.arrow_downward_rounded,
                        color: scheme.outline,
                      ),
                      const SizedBox(width: 4),

                      // Delete with hover effect
                      _HoverIconButton(
                        tooltip: 'Remove',
                        onPressed: widget.onDelete,
                        icon: Icons.delete_outline,
                        color: scheme.error,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Name field
                  TextFormField(
                    controller: widget.controller,
                    decoration: InputDecoration(
                      labelText: 'Room name *',
                      hintText: 'e.g., Lettuce',
                      prefixIcon: const Icon(Icons.badge_outlined, size: 20),
                      isDense: true,
                      filled: true,
                      fillColor: scheme.surfaceContainerHighest.withValues(alpha: .35),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: scheme.primary, width: 2),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: scheme.error, width: 2),
                      ),
                      errorText: _error,
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Mode segmented control
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'manual',
                        label: Text('Manual'),
                        icon: Icon(Icons.touch_app_outlined, size: 18),
                      ),
                      ButtonSegment(
                        value: 'autopilot',
                        label: Text('Autopilot'),
                        icon: Icon(Icons.auto_mode_outlined, size: 18),
                      ),
                    ],
                    selected: {widget.mode},
                    onSelectionChanged: (set) => widget.onModeChanged(set.first),
                    showSelectedIcon: false,
                    style: ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      padding: WidgetStateProperty.all(
                        const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      shape: WidgetStateProperty.all(
                        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper widget for hover icon buttons
class _HoverIconButton extends StatefulWidget {
  final String tooltip;
  final VoidCallback? onPressed;
  final IconData icon;
  final Color color;

  const _HoverIconButton({
    required this.tooltip,
    required this.onPressed,
    required this.icon,
    required this.color,
  });

  @override
  State<_HoverIconButton> createState() => _HoverIconButtonState();
}

class _HoverIconButtonState extends State<_HoverIconButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered && widget.onPressed != null ? 1.15 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: IconButton(
          tooltip: widget.tooltip,
          onPressed: widget.onPressed,
          icon: Icon(widget.icon),
          color: widget.color,
          iconSize: 20,
        ),
      ),
    );
  }
}
