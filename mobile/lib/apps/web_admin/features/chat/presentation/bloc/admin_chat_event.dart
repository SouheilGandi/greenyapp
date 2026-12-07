part of 'admin_chat_bloc.dart';

@immutable
abstract class AdminChatEvent {}

class AdminChatStarted extends AdminChatEvent {}

class AdminChatUserSelected extends AdminChatEvent {
  final String userId;
  AdminChatUserSelected(this.userId);
}

class AdminChatMessageSent extends AdminChatEvent {
  final String text;
  AdminChatMessageSent(this.text);
}

class AdminChatMessageReceived extends AdminChatEvent {
  final String userId;
  final ChatMessage message;

  AdminChatMessageReceived(this.userId, this.message);
}
