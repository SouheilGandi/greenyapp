import 'package:greenyapp/apps/mobile_user/features/user_chat/data/models/chat_message.dart';
import 'package:greenyapp/apps/mobile_user/features/user_chat/data/models/user_chat_message_result.dart';

abstract class UserChatRepository {
  Future<UserChatMessageResult> fetchConversation();
  Future<ChatMessage> sendMessage(String text);
  Future<void> markConversationAsRead();
}
