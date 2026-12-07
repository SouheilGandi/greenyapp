import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/chat/presentation/bloc/admin_chat_bloc.dart';

import 'package:greenyapp/apps/web_admin/features/users/data/models/admin_user.dart';
import 'package:greenyapp/apps/web_admin/features/chat/presentation/widgets/chat_bubble.dart';

class ChatPanel extends StatefulWidget {
  const ChatPanel({super.key});

  @override
  State<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends State<ChatPanel> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollCtrl.hasClients) return;
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  void _sendMessage(BuildContext context, AdminChatState state) {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || state.selectedUserId == null) return;

    context.read<AdminChatBloc>().add(AdminChatMessageSent(text));
    _msgCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return BlocConsumer<AdminChatBloc, AdminChatState>(
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.error!)));
        }
        _scrollToBottom();
      },
      builder: (context, state) {
        final selectedUser = _selectedUser(state);

        return Column(
          children: [
            _ChatHeader(selectedUser: selectedUser, colorScheme: scheme),

            if (selectedUser != null)
              _RetentionBanner(
                retentionDays: state.retentionDays,
                daysRemaining: state.daysRemaining,
                colorScheme: scheme,
              ),

            // messages
            Expanded(
              child:
                  selectedUser == null
                      ? _EmptyState(
                        icon: Icons.forum_outlined,
                        message: 'Select a conversation to start chatting',
                        colorScheme: scheme,
                      )
                      : state.loadingMessages
                      ? const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : state.messages.isEmpty
                      ? _EmptyState(
                        icon: Icons.chat_bubble_outline,
                        message: 'No messages yet.\nStart the conversation!',
                        colorScheme: scheme,
                      )
                      : Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              scheme.surface,
                              HSLColor.fromColor(
                                scheme.surface,
                              ).withLightness(0.97).toColor(),
                            ],
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: ListView.builder(
                            controller: _scrollCtrl,
                            itemCount: state.messages.length,
                            itemBuilder: (ctx, index) {
                              final msg = state.messages[index];
                              return ChatBubble(
                                message: msg,
                                fromMe: msg.fromAdmin,
                              );
                            },
                          ),
                        ),
                      ),
            ),

            if (selectedUser != null)
              _ChatInputBar(
                controller: _msgCtrl,
                sending: state.sending,
                onSend: () => _sendMessage(context, state),
              ),
          ],
        );
      },
    );
  }
}

// ---------- header ----------

class _ChatHeader extends StatelessWidget {
  final AdminUser? selectedUser;
  final ColorScheme colorScheme;

  const _ChatHeader({required this.selectedUser, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    final title =
        selectedUser == null
            ? 'No conversation selected'
            : _displayName(selectedUser!);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.surface,
            HSLColor.fromColor(
              colorScheme.primary,
            ).withLightness(0.97).withSaturation(0.3).toColor(),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (selectedUser != null) ...[
            Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        colorScheme.primary.withValues(alpha: 0.2),
                        colorScheme.primary.withValues(alpha: 0.1),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  padding: const EdgeInsets.all(2),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: colorScheme.primaryContainer,
                    child: Text(
                      (selectedUser!.firstName ?? selectedUser!.email)
                          .substring(0, 1)
                          .toUpperCase(),
                      style: TextStyle(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                // Positioned(
                //   right: 0,
                //   bottom: 0,
                //   child: Container(
                //     width: 12,
                //     height: 12,
                //     decoration: BoxDecoration(
                //       color: Colors.green,
                //       shape: BoxShape.circle,
                //       border: Border.all(
                //         color: colorScheme.surface,
                //         width: 2,
                //       ),
                //     ),
                //   ),
                // ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    selectedUser!.email,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.outline,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            Icon(
              Icons.chat_bubble_outline,
              color: colorScheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          // const SizedBox(width: 12),
          // if (selectedUser != null)
          //   Container(
          //     padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          //     decoration: BoxDecoration(
          //       color: Colors.green.withValues(alpha: 0.1),
          //       borderRadius: BorderRadius.circular(12),
          //       border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
          //     ),
          //     child: Row(
          //       mainAxisSize: MainAxisSize.min,
          //       children: [
          //         Icon(Icons.circle, size: 8, color: Colors.green),
          //         const SizedBox(width: 6),
          //         Text(
          //           'Active',
          //           style: TextStyle(
          //             color: Colors.green.shade700,
          //             fontSize: 11,
          //             fontWeight: FontWeight.w600,
          //           ),
          //         ),
          //       ],
          //     ),
          //   ),
        ],
      ),
    );
  }

  String _displayName(AdminUser u) {
    final full = '${u.firstName ?? ''} ${u.lastName ?? ''}'.trim();
    return full.isEmpty ? u.email : full;
  }
}

// ---------- retention banner ----------

class _RetentionBanner extends StatelessWidget {
  final int retentionDays;
  final ColorScheme colorScheme;
  final int? daysRemaining;

  const _RetentionBanner({
    required this.retentionDays,
    required this.colorScheme,
    this.daysRemaining,
  });

  @override
  Widget build(BuildContext context) {
    String text;
    IconData icon;
    Color bgColor;
    Color textColor;

    if (daysRemaining != null) {
      final dr = daysRemaining!;
      final plural = dr == 1 ? '' : 's';

      text =
          'Messages for this chat will be automatically deleted in $dr day$plural. '
          '(Each chat can only be available for $retentionDays days from the first message.)';
      icon = Icons.schedule;
      bgColor = colorScheme.errorContainer.withValues(alpha: 0.3);
      textColor = colorScheme.error;
    } else {
      text = 'Messages are kept for up to $retentionDays days.';
      icon = Icons.info_outline;
      bgColor = colorScheme.secondaryContainer.withValues(alpha: 0.4);
      textColor = colorScheme.onSecondaryContainer;
    }

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: textColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: textColor,
                fontSize: 12.5,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- input bar ----------

class _ChatInputBar extends StatefulWidget {
  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  const _ChatInputBar({
    required this.controller,
    required this.sending,
    required this.onSend,
  });

  @override
  State<_ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<_ChatInputBar> {
  bool _isFocused = false;
  static const _radius = 24.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: scheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Focus(
              onFocusChange: (focused) {
                setState(() => _isFocused = focused);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(_radius),
                  border: Border.all(
                    color:
                        _isFocused
                            ? scheme.primary
                            : scheme.outline.withValues(alpha: 0.3),
                    width: _isFocused ? 2 : 1,
                  ),
                  boxShadow:
                      _isFocused
                          ? [
                            BoxShadow(
                              color: scheme.primary.withValues(alpha: 0.1),
                              blurRadius: 8,
                            ),
                          ]
                          : [],
                ),
                // 🔑 Clip the TextField to the same radius
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(_radius),
                  child: TextField(
                    controller: widget.controller,
                    minLines: 1,
                    maxLines: 4,
                    style: const TextStyle(fontSize: 14.5),
                    decoration: InputDecoration(
                      hintText: 'Type your message...',
                      hintStyle: TextStyle(
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.5),
                      ),
                      // override any global theme that might add its own shape
                      filled: true,
                      fillColor: scheme.surface, // same as background
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                    ),
                    onSubmitted: (_) => widget.onSend(),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // your send button stays exactly as it is
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  scheme.primary,
                  HSLColor.fromColor(
                    scheme.primary,
                  ).withLightness(0.5).toColor(),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(_radius),
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.sending ? null : widget.onSend,
                borderRadius: BorderRadius.circular(_radius),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.sending)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      else
                        const Icon(Icons.send, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        widget.sending ? 'Sending...' : 'Send',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- empty state ----------

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final ColorScheme colorScheme;

  const _EmptyState({
    required this.icon,
    required this.message,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colorScheme.surface,
            HSLColor.fromColor(
              colorScheme.surface,
            ).withLightness(0.97).toColor(),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    colorScheme.primary.withValues(alpha: 0.1),
                    colorScheme.primary.withValues(alpha: 0.05),
                  ],
                ),
              ),
              child: Icon(
                icon,
                size: 48,
                color: colorScheme.primary.withValues(alpha: 0.4),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- helper ----------

AdminUser? _selectedUser(AdminChatState state) {
  final id = state.selectedUserId;
  if (id == null) return null;
  try {
    return state.users.firstWhere((u) => u.id == id);
  } catch (_) {
    return null;
  }
}
