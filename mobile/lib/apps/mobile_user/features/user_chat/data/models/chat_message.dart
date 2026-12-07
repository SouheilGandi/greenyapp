import 'package:flutter/material.dart';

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

  bool get isFromUser => senderRole == 'user';
  bool get isFromAdmin => senderRole == 'admin';

  ChatMessage copyWith({
    String? id,
    String? userId,
    String? senderRole,
    String? senderId,
    String? text,
    DateTime? createdAt,
    DateTime? expireAt,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      senderRole: senderRole ?? this.senderRole,
      senderId: senderId ?? this.senderId,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      expireAt: expireAt ?? this.expireAt,
    );
  }

  // factory ChatMessage.fromJson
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
