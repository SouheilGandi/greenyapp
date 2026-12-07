part of 'admin_chat_bloc.dart';

@immutable
class AdminChatState {
  final bool loadingUsers;
  final bool loadingMessages;
  final bool sending;
  final String? error;

  final List<AdminUser> users;
  final String? selectedUserId;
  final List<ChatMessage> messages;
  final int retentionDays;
  final int? daysRemaining;

  final List<AdminConversationOverview> conversations;

  const AdminChatState({
    this.loadingUsers = false,
    this.loadingMessages = false,
    this.sending = false,
    this.error,
    this.users = const [],
    this.selectedUserId,
    this.messages = const [],
    this.retentionDays = 7,
    this.daysRemaining,
    this.conversations = const [],
  });

  AdminChatState copyWith({
    bool? loadingUsers,
    bool? loadingMessages,
    bool? sending,
    String? error,
    List<AdminUser>? users,
    String? selectedUserId,
    List<ChatMessage>? messages,
    int? retentionDays,
    int? daysRemaining,
    List<AdminConversationOverview>? conversations,
  }) {
    return AdminChatState(
      loadingUsers: loadingUsers ?? this.loadingUsers,
      loadingMessages: loadingMessages ?? this.loadingMessages,
      sending: sending ?? this.sending,
      error: error,
      users: users ?? this.users,
      selectedUserId: selectedUserId ?? this.selectedUserId,
      messages: messages ?? this.messages,
      retentionDays: retentionDays ?? this.retentionDays,
      daysRemaining: daysRemaining ?? this.daysRemaining,
      conversations: conversations ?? this.conversations,
    );
  }
}
