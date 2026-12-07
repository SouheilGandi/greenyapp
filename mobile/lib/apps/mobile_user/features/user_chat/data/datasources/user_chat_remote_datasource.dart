import 'package:dio/dio.dart';
import 'package:greenyapp/apps/mobile_user/features/user_chat/data/models/chat_message.dart';
import 'package:greenyapp/apps/mobile_user/features/user_chat/data/models/user_chat_message_result.dart';
import 'package:greenyapp/shared/core/network/dio/dio_client.dart';

abstract class UserChatRemoteDataSource {
  Future<UserChatMessageResult> fetchConversation();
  Future<ChatMessage> sendMessage(String text);
  Future<void> markConversationAsRead();
}

class UserChatRemoteDatasourceImpl implements UserChatRemoteDataSource {
  final DioClient _dio;
  UserChatRemoteDatasourceImpl(this._dio);
  @override
  Future<UserChatMessageResult> fetchConversation() async {
    final Response res = await _dio.get('/user/chat');
    final body = res.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    final list = (data['messages'] as List?) ?? const [];

    final retentionDays =
        data['retentionDays'] is int ? data['retentionDays'] as int : 7;

    final int? daysRemaining =
        data['daysRemaining'] is int ? data['daysRemaining'] as int : null;

    final messages = list
        .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);

    return UserChatMessageResult(
      messages: messages,
      retentionDays: retentionDays,
      remainingDays: daysRemaining,
    );
  }

  @override
  Future<ChatMessage> sendMessage(String text) async {
    final Response res = await _dio.post(
      '/user/chat/messages',
      data: {'text': text},
    );

    final body = res.data as Map<String, dynamic>;
    final data = (body['data'] ?? {}) as Map<String, dynamic>;
    final msgJson = (data['message'] ?? data['msg']) as Map<String, dynamic>;
    return ChatMessage.fromJson(msgJson);
  }

  @override
  Future<void> markConversationAsRead() async {
    await _dio.post('/user/chat/read');
  }
}
