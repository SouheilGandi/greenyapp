import 'package:dio/dio.dart';
import 'package:greenyapp/apps/web_admin/features/chat/data/models/admin_conversation_overview.dart';
import 'package:greenyapp/apps/web_admin/features/chat/data/models/chat_message.dart';
import 'package:greenyapp/shared/core/network/dio/dio_client.dart';

class AdminChatMessageResult {
  final List<ChatMessage> messages;
  final int retentionDays;
  final int? daysRemaining;
  const AdminChatMessageResult({
    required this.messages,
    required this.retentionDays,
    this.daysRemaining,
  });
}

abstract class AdminChatRemoteDataSource {
  Future<AdminChatMessageResult> fetchMessagesForUser(String userId);
  Future<ChatMessage> sendAdminMessage({
    required String userId,
    required String text,
  });
  Future<List<AdminConversationOverview>> fetchConversationsOverview();
  Future<void> markConversationAsRead(String userId);
}

class AdminChatRemoteDatasourceImpl implements AdminChatRemoteDataSource {
  final DioClient _dio;
  AdminChatRemoteDatasourceImpl(this._dio);

  @override
  Future<AdminChatMessageResult> fetchMessagesForUser(String userId) async {
    final Response res = await _dio.get('/admin/chat/$userId');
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

    return AdminChatMessageResult(
      messages: messages,
      retentionDays: retentionDays,
      daysRemaining: daysRemaining,
    );
  }

  @override
  Future<ChatMessage> sendAdminMessage({
    required String userId,
    required String text,
  }) async {
    final Response res = await _dio.post(
      '/admin/chat/$userId/messages',
      data: {'text': text},
    );

    final body = res.data as Map<String, dynamic>;
    final data = (body['data'] ?? {}) as Map<String, dynamic>;
    final msgJson = (data['message'] ?? data['msg']) as Map<String, dynamic>;
    return ChatMessage.fromJson(msgJson);
  }

  @override
  Future<List<AdminConversationOverview>> fetchConversationsOverview() async {
    final Response res = await _dio.get('/admin/chat/overview');
    final body = res.data as Map<String, dynamic>;
    final data = (body['data'] ?? {}) as Map<String, dynamic>;
    final list = (data['conversations'] as List<dynamic>? ?? const []);

    return list
        .map(
          (e) => AdminConversationOverview.fromJson(e as Map<String, dynamic>),
        )
        .toList(growable: false);
  }

  @override
  Future<void> markConversationAsRead(String userId) async {
    await _dio.post('/admin/chat/$userId/read');
  }
}
