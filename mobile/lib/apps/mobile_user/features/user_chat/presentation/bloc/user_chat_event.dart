part of 'user_chat_bloc.dart';

abstract class UserChatEvent extends Equatable {
  const UserChatEvent();

  @override
  List<Object?> get props => [];
}

class UserChatStarted extends UserChatEvent {
  const UserChatStarted();
}

class UserChatRefreshed extends UserChatEvent {
  const UserChatRefreshed();
}

class UserChatMessageSent extends UserChatEvent {
  final String text;
  const UserChatMessageSent(this.text);

  @override
  List<Object?> get props => [text];
}

class UserChatMessageReceived extends UserChatEvent {
  final ChatMessage message;
  const UserChatMessageReceived(this.message);

  @override
  List<Object?> get props => [message];
}
