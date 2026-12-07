import 'package:flutter/material.dart';

class WebAppbar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final VoidCallback? onMenuPressed;

  const WebAppbar({
    super.key,
    required this.title,
    this.actions,
    this.onMenuPressed,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final scheme = Theme.of(context).colorScheme;

    // Responsive font size
    final double fontSize = width >= 900
        ? 40 // Desktop
        : width >= 600
            ? 32 // Tablet
            : 24; // Mobile

    // Responsive padding
    final double horizontalPadding = width >= 900
        ? 24
        : width >= 600
            ? 20
            : 16;

    return Container(
      height: preferredSize.height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            HSLColor.fromColor(scheme.primary)
                .withLightness(0.98)
                .withSaturation(0.3)
                .toColor(),
            scheme.surface,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Row(
            children: [
              // Menu Button
              if (onMenuPressed != null)
                _MenuButton(
                  onPressed: onMenuPressed!,
                  colorScheme: scheme,
                ),
              if (onMenuPressed != null) const SizedBox(width: 16),

              // Title
              Expanded(
                child: Center(
                  child: ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [
                        scheme.primary,
                        HSLColor.fromColor(scheme.primary)
                            .withLightness(0.6)
                            .toColor(),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ).createShader(bounds),
                    child: Text(
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: fontSize,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),

              // Actions
              if (actions != null) ...[
                const SizedBox(width: 16),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: actions!
                      .map((action) => Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: action,
                          ))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(60);
}

class _MenuButton extends StatefulWidget {
  final VoidCallback onPressed;
  final ColorScheme colorScheme;

  const _MenuButton({
    required this.onPressed,
    required this.colorScheme,
  });

  @override
  State<_MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<_MenuButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: _isHovered
              ? widget.colorScheme.primaryContainer.withValues(alpha: 0.4)
              : widget.colorScheme.primaryContainer.withValues(alpha: 0.2),
          shape: BoxShape.circle,
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: widget.colorScheme.primary.withValues(alpha: 0.2),
                    blurRadius: 8,
                    spreadRadius: 0,
                  ),
                ]
              : [],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Icon(
                Icons.menu,
                color: widget.colorScheme.primary,
                size: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
