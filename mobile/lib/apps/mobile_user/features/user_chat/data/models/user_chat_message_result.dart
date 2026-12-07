import 'package:greenyapp/apps/mobile_user/features/user_chat/data/models/chat_message.dart';

class UserChatMessageResult {
  final List<ChatMessage> messages;
  final int retentionDays;
  final int? remainingDays;
  const UserChatMessageResult({
    required this.messages,
    required this.retentionDays,
    this.remainingDays,
  });
}
