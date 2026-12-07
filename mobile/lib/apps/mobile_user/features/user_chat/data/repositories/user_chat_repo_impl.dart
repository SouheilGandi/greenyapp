import 'package:greenyapp/apps/mobile_user/features/user_chat/data/datasources/user_chat_remote_datasource.dart';
import 'package:greenyapp/apps/mobile_user/features/user_chat/data/models/chat_message.dart';
import 'package:greenyapp/apps/mobile_user/features/user_chat/data/models/user_chat_message_result.dart';
import 'package:greenyapp/apps/mobile_user/features/user_chat/domain/repositories/user_chat_repo.dart';

class UserChatRepositoryImpl implements UserChatRepository {
  final UserChatRemoteDataSource _remote;
  UserChatRepositoryImpl(this._remote);
  @override
  Future<UserChatMessageResult> fetchConversation() async =>
      _remote.fetchConversation();

  @override
  Future<void> markConversationAsRead() async =>
      _remote.markConversationAsRead();

  @override
  Future<ChatMessage> sendMessage(String text) async =>
      _remote.sendMessage(text);
}
