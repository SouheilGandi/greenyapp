import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:greenyapp/apps/mobile_user/features/user_chat/presentation/bloc/user_chat_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/user_chat/data/models/chat_message.dart';
import 'package:greenyapp/apps/mobile_user/features/user_chat/presentation/widgets/user_chat_bubble.dart';
import 'package:greenyapp/apps/mobile_user/widgets/app_bar/app_bar.dart';
import 'package:greenyapp/shared/core/constants/app_colors.dart';
import 'package:greenyapp/shared/core/di/service_locator.dart' as sl;

class UserChatPage extends StatelessWidget {
  const UserChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl.sl<UserChatBloc>()..add(const UserChatStarted()),
      child: const _UserChatScaffold(),
    );
  }
}

class _UserChatScaffold extends StatefulWidget {
  const _UserChatScaffold();

  @override
  State<_UserChatScaffold> createState() => _UserChatScaffoldState();
}

class _UserChatScaffoldState extends State<_UserChatScaffold> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final position = _scrollController.position;
      _scrollController.jumpTo(position.maxScrollExtent);
    });
  }

  void _send(BuildContext context) {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    context.read<UserChatBloc>().add(UserChatMessageSent(text));
    _controller.clear();

    // scroll after a small delay so the new message is laid out
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<UserChatBloc, UserChatState>(
      listenWhen:
          (previous, current) =>
              previous.messages.length != current.messages.length ||
              previous.error != current.error ||
              previous.loading != current.loading,
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.error!,
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: theme.colorScheme.error,
            ),
          );
        }
        if (!state.loading && state.messages.isNotEmpty) {
          _scrollToBottom();
        }
      },
      builder: (context, state) {
        final subtitle = _buildSubtitle(state);

        return Scaffold(
          appBar: customAppBar('Chat'),
          body: Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                alignment: Alignment.center,
                color: AppColors.primaryColor.withValues(alpha: 0.1),
                child: Text(subtitle ?? ''),
              ),
              Expanded(
                child:
                    state.loading && state.messages.isEmpty
                        ? const Center(child: CircularProgressIndicator())
                        : _MessagesList(
                          messages: state.messages,
                          controller: _scrollController,
                        ),
              ),
              const Divider(height: 1),
              _InputBar(
                controller: _controller,
                onSend: () => _send(context),
                sending: state.sending,
              ),
            ],
          ),
        );
      },
    );
  }

  String? _buildSubtitle(UserChatState state) {
    final d = state.retentionDays;
    final r = state.remainingDays;
    if (r != null) {
      return 'Messages are kept for $d days • ($r days remaining)';
    }
    return 'Messages kept for $d days';
  }
}

class _MessagesList extends StatelessWidget {
  final List<ChatMessage> messages;
  final ScrollController controller;

  const _MessagesList({required this.messages, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Text(
            'Start a conversation to contact the admin team.\nThey will reply here.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      controller: controller,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final msg = messages[index];
        final isUser = msg.isFromUser;
        return UserChatBubble(message: msg, isUser: isUser);
      },
    );
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool sending;

  const _InputBar({
    required this.controller,
    required this.onSend,
    required this.sending,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12).copyWith(bottom: 8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Type your message...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(24)),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: sending ? null : onSend,
              icon:
                  sending
                      ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : Icon(
                        Icons.send_rounded,
                        color: theme.colorScheme.primary,
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
