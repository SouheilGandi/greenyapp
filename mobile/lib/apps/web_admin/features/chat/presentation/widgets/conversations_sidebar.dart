import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/chat/data/models/admin_conversation_overview.dart';
import 'package:greenyapp/apps/web_admin/features/chat/presentation/bloc/admin_chat_bloc.dart';

import 'package:greenyapp/apps/web_admin/features/users/data/models/admin_user.dart';

class ConversationsSidebar extends StatefulWidget {
  final double width;

  const ConversationsSidebar({super.key, this.width = 280});

  @override
  State<ConversationsSidebar> createState() => _ConversationsSidebarState();
}

class _ConversationsSidebarState extends State<ConversationsSidebar> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: widget.width,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            HSLColor.fromColor(scheme.surface).withLightness(0.98).toColor(),
            scheme.surface,
          ],
        ),
      ),
      child: BlocBuilder<AdminChatBloc, AdminChatState>(
        builder: (context, state) {
          final bloc = context.read<AdminChatBloc>();

          final query = _searchCtrl.text.trim().toLowerCase();
          final filteredUsers =
              state.users.where((u) {
                if (query.isEmpty) return true;
                final name =
                    '${u.firstName ?? ''} ${u.lastName ?? ''} ${u.email}'
                        .toLowerCase();
                return name.contains(query);
              }).toList();
          // sort by lastMessageAt desc (most recent conversations first)
          filteredUsers.sort((a, b) {
            final convA = conversationForUser(state, a.id);
            final convB = conversationForUser(state, b.id);

            final aTime = convA?.lastMessageAt;
            final bTime = convB?.lastMessageAt;

            // If both have no messages, fallback to name
            if (aTime == null && bTime == null) {
              return _displayName(a).compareTo(_displayName(b));
            }
            // Users with no messages go to the bottom
            if (aTime == null) return 1;
            if (bTime == null) return -1;

            // Newest first
            return bTime.compareTo(aTime);
          });

          return Column(
            children: [
              // search
              Padding(
                padding: const EdgeInsets.all(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      prefixIcon: Icon(
                        Icons.search,
                        color: scheme.primary.withValues(alpha: 0.7),
                        size: 20,
                      ),
                      hintText: 'Search conversations...',
                      hintStyle: TextStyle(
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.5),
                        fontSize: 14,
                      ),
                      isDense: true,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ),

              // content
              if (state.loadingUsers)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else if (state.error != null && state.users.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48,
                          color: scheme.error.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 12),
                        const Text('Failed to load users.'),
                        const SizedBox(height: 12),
                        FilledButton.tonal(
                          onPressed: () {
                            context.read<AdminChatBloc>().add(
                              AdminChatStarted(),
                            );
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              else if (filteredUsers.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 48,
                          color: scheme.onSurfaceVariant.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No users found.',
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: filteredUsers.length,
                    itemBuilder: (ctx, index) {
                      final user = filteredUsers[index];
                      final isSelected = user.id == state.selectedUserId;

                      //find conv overview
                      AdminConversationOverview? overview;
                      try {
                        overview = state.conversations.firstWhere(
                          (c) => c.userId == user.id,
                        );
                      } catch (_) {
                        overview = null;
                      }

                      final unread = overview?.unreadForAdmin ?? 0;
                      final lastText =
                          overview?.lastMessageText ?? 'No messages yet';
                      final lastAt = overview?.lastMessageAt;
                      return _ConversationTile(
                        user: user,
                        isSelected: isSelected,
                        onTap: () => bloc.add(AdminChatUserSelected(user.id)),
                        colorScheme: scheme,
                        unreadCount: unread,
                        lastMessageText: lastText,
                        lastMessageAt: lastAt,
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ConversationTile extends StatefulWidget {
  final AdminUser user;
  final bool isSelected;
  final VoidCallback onTap;
  final ColorScheme colorScheme;

  final int unreadCount;
  final String? lastMessageText;
  final DateTime? lastMessageAt;

  const _ConversationTile({
    required this.user,
    required this.isSelected,
    required this.onTap,
    required this.colorScheme,
    this.unreadCount = 0,
    this.lastMessageText,
    this.lastMessageAt,
  });

  @override
  State<_ConversationTile> createState() => _ConversationTileState();
}

class _ConversationTileState extends State<_ConversationTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final displayName = _displayName(widget.user);

    String subtitleText;
    if (widget.lastMessageText != null &&
        widget.lastMessageText!.trim().isNotEmpty) {
      subtitleText = widget.lastMessageText!;
    } else {
      subtitleText = 'No messages yet';
    }

    String? timeText;
    if (widget.lastMessageAt != null) {
      final h = widget.lastMessageAt!.hour.toString().padLeft(2, '0');
      final m = widget.lastMessageAt!.minute.toString().padLeft(2, '0');
      timeText = '$h:$m';
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          gradient:
              widget.isSelected
                  ? LinearGradient(
                    colors: [
                      widget.colorScheme.primary.withValues(alpha: 0.15),
                      widget.colorScheme.primary.withValues(alpha: 0.08),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                  : null,
          color:
              _isHovered && !widget.isSelected
                  ? widget.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  )
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border:
              widget.isSelected
                  ? Border.all(
                    color: widget.colorScheme.primary.withValues(alpha: 0.3),
                    width: 1.5,
                  )
                  : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              widget.colorScheme.primary.withValues(alpha: 0.2),
                              widget.colorScheme.primary.withValues(alpha: 0.1),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        padding: const EdgeInsets.all(2),
                        child: CircleAvatar(
                          radius: 22,
                          backgroundColor: widget.colorScheme.primaryContainer,
                          child: Text(
                            (widget.user.firstName ?? widget.user.email)
                                .substring(0, 1)
                                .toUpperCase(),
                            style: TextStyle(
                              color: widget.colorScheme.onPrimaryContainer,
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
                      //         color: widget.colorScheme.surface,
                      //         width: 2,
                      //       ),
                      //       boxShadow: [
                      //         BoxShadow(
                      //           color: Colors.green.withValues(alpha: 0.4),
                      //           blurRadius: 4,
                      //         ),
                      //       ],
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
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight:
                                      widget.unreadCount > 0
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                  fontSize: 14,
                                  color:
                                      widget.isSelected
                                          ? widget.colorScheme.primary
                                          : widget.colorScheme.onSurface,
                                ),
                              ),
                            ),
                            if (timeText != null) ...[
                              const SizedBox(width: 8),
                              Text(
                                timeText,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: widget.colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.7),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                subtitleText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: widget.colorScheme.onSurfaceVariant,
                                  fontWeight:
                                      widget.unreadCount > 0
                                          ? FontWeight.w500
                                          : FontWeight.normal,
                                ),
                              ),
                            ),
                            if (widget.unreadCount > 0) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      widget.colorScheme.primary,
                                      HSLColor.fromColor(
                                        widget.colorScheme.primary,
                                      ).withLightness(0.5).toColor(),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: widget.colorScheme.primary
                                          .withValues(alpha: 0.4),
                                      blurRadius: 6,
                                      spreadRadius: 0,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  widget.unreadCount.toString(),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

AdminConversationOverview? conversationForUser(
  AdminChatState state,
  String userId,
) {
  try {
    return state.conversations.firstWhere((c) => c.userId == userId);
  } catch (_) {
    return null;
  }
}

String _displayName(AdminUser u) {
  final full = '${u.firstName ?? ''} ${u.lastName ?? ''}'.trim();
  return full.isEmpty ? u.email : full;
}
