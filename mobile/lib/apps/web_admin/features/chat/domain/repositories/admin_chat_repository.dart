import 'package:greenyapp/apps/web_admin/features/chat/data/datasources/admin_chat_remote_datasource.dart';
import 'package:greenyapp/apps/web_admin/features/chat/data/models/admin_conversation_overview.dart';
import 'package:greenyapp/apps/web_admin/features/chat/data/models/chat_message.dart';

abstract class AdminChatRepository {
  Future<AdminChatMessageResult> getMessagesForUser(String userId);
  Future<ChatMessage> sendAdminMessage({
    required String userId,
    required String text,
  });
  Future<List<AdminConversationOverview>> getConversationsOverview();
  Future<void> markConversationAsRead(String userId);
}

class AdminChatRepositoryImpl implements AdminChatRepository {
  final AdminChatRemoteDataSource _remote;
  AdminChatRepositoryImpl(this._remote);

  @override
  Future<AdminChatMessageResult> getMessagesForUser(String userId) =>
      _remote.fetchMessagesForUser(userId);
  @override
  Future<ChatMessage> sendAdminMessage({
    required String userId,
    required String text,
  }) => _remote.sendAdminMessage(userId: userId, text: text);

  @override
  Future<List<AdminConversationOverview>> getConversationsOverview() =>
      _remote.fetchConversationsOverview();

  @override
  Future<void> markConversationAsRead(String userId) =>
      _remote.markConversationAsRead(userId);
}
