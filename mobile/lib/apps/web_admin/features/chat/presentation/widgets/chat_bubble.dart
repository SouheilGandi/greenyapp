import 'package:flutter/material.dart';
import 'package:greenyapp/apps/web_admin/features/chat/data/models/chat_message.dart';

class ChatBubble extends StatefulWidget {
  final ChatMessage message;
  final bool fromMe;
  const ChatBubble({super.key, required this.message, required this.fromMe});

  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset(widget.fromMe ? 0.1 : -0.1, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final align = widget.fromMe ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    
    // Modern gradient colors for sent messages
    final gradientColors = widget.fromMe
        ? [
            HSLColor.fromColor(scheme.primary).withLightness(0.45).toColor(),
            HSLColor.fromColor(scheme.primary).withLightness(0.55).toColor(),
          ]
        : [scheme.surfaceContainerHighest, scheme.surfaceContainerHighest];

    final textColor = widget.fromMe ? Colors.white : scheme.onSurface;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: Column(
              crossAxisAlignment: align,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  constraints: const BoxConstraints(maxWidth: 480),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: widget.fromMe
                        ? LinearGradient(
                            colors: gradientColors,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: widget.fromMe ? null : gradientColors[0],
                    borderRadius: BorderRadius.circular(18).copyWith(
                      bottomLeft: Radius.circular(widget.fromMe ? 18 : 4),
                      bottomRight: Radius.circular(widget.fromMe ? 4 : 18),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: widget.fromMe
                            ? scheme.primary.withValues(alpha: 0.3)
                            : Colors.black.withValues(alpha: 0.08),
                        blurRadius: _isHovered ? 12 : 8,
                        offset: Offset(0, _isHovered ? 3 : 2),
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: Text(
                    widget.message.text,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 14.5,
                      height: 1.4,
                      letterSpacing: 0.1,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: EdgeInsets.only(
                    left: widget.fromMe ? 0 : 4,
                    right: widget.fromMe ? 4 : 0,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        widget.fromMe ? Icons.done_all : Icons.schedule,
                        size: 12,
                        color: scheme.outline.withValues(alpha: 0.6),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatTime(widget.message.createdAt),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.outline.withValues(alpha: 0.8),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _formatTime(DateTime dt) {
    final now = DateTime.now();

    // Strip time part to compare just the date
    final today = DateTime(now.year, now.month, now.day);
    final msgDate = DateTime(dt.year, dt.month, dt.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final timePart = '$h:$m';

    if (msgDate == today) {
      // Today → show only time
      return timePart;
    } else if (msgDate == yesterday) {
      // Yesterday
      return 'Yesterday $timePart';
    } else {
      // Older → DD/MM + time
      final d = dt.day.toString().padLeft(2, '0');
      final mo = dt.month.toString().padLeft(2, '0');
      return '$d/$mo $timePart';
    }
  }
}
