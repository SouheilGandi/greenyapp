class AdminConversationOverview {
  final String userId;
  final int unreadForAdmin;
  final String? lastMessageText;
  final DateTime? lastMessageAt;
  final String? lastMessageSenderRole;

  const AdminConversationOverview({
    required this.userId,
    required this.unreadForAdmin,
    this.lastMessageText,
    this.lastMessageAt,
    this.lastMessageSenderRole,
  });

  factory AdminConversationOverview.fromJson(Map<String, dynamic> json) {
    return AdminConversationOverview(
      userId: json['userId'] as String,
      unreadForAdmin: (json['unreadForAdmin'] ?? 0) as int,
      lastMessageText: json['lastMessageText'] as String?,
      lastMessageAt:
          json['lastMessageAt'] != null
              ? DateTime.parse(json['lastMessageAt'] as String)
              : null,
      lastMessageSenderRole: json['lastMessageSenderRole'] as String?,
    );
  }
}
