part of 'user_chat_bloc.dart';

class UserChatState extends Equatable {
  final bool loading;
  final bool sending;
  final String? error;
  final List<ChatMessage> messages;
  final int retentionDays;
  final int? remainingDays;

  const UserChatState({
    this.loading = false,
    this.sending = false,
    this.error,
    this.messages = const [],
    this.retentionDays = 7,
    this.remainingDays,
  });

  UserChatState copyWith({
    bool? loading,
    bool? sending,
    String? error,
    List<ChatMessage>? messages,
    int? retentionDays,
    int? remainingDays,
  }) {
    return UserChatState(
      loading: loading ?? this.loading,
      sending: sending ?? this.sending,
      error: error,
      messages: messages ?? this.messages,
      retentionDays: retentionDays ?? this.retentionDays,
      remainingDays: remainingDays ?? this.remainingDays,
    );
  }

  @override
  List<Object?> get props => [
    loading,
    sending,
    error,
    messages,
    retentionDays,
    remainingDays,
  ];
}

class UserChatInitial extends UserChatState {}
