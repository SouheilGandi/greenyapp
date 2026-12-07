import 'package:meta/meta.dart';

@immutable
class ChatMessage {
  final String id;
  final String userId;
  final String senderRole;
  final String senderId;
  final String text;
  final DateTime createdAt;
  final DateTime? expireAt;

  const ChatMessage({
    required this.id,
    required this.userId,
    required this.senderRole,
    required this.senderId,
    required this.text,
    required this.createdAt,
    this.expireAt,
  });

  bool get fromUser => senderRole == 'user';
  bool get fromAdmin => senderRole == 'admin';

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final created = json['createdAt']?.toString();
    final expire = json['expireAt'];
    return ChatMessage(
      id: (json['_id'] ?? json['id']).toString(),
      userId: json['userId'].toString(),
      senderRole: json['senderRole']?.toString() ?? 'user',
      senderId: json['senderId']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      createdAt: created != null ? DateTime.parse(created) : DateTime.now(),
      expireAt: expire == null ? null : DateTime.parse(expire.toString()),
    );
  }
}
