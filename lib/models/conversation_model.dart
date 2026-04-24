import 'message_model.dart';

class ConversationModel {
  final String conversationId; // userId or groupId
  final String type; // "individual" or "group"
  final List<MessageModel> messages;
  final DateTime lastMessageAt;

  ConversationModel({
    required this.conversationId,
    required this.type,
    this.messages = const [],
    DateTime? lastMessageAt,
  }) : lastMessageAt = lastMessageAt ?? DateTime.now();

  // Get unread message count
  int get unreadCount =>
      messages.where((m) => m.from != "me" && !m.read).length;

  // Get last message
  MessageModel? get lastMessage => messages.isNotEmpty ? messages.last : null;

  // Get preview text
  String get preview {
    if (messages.isEmpty) {
      return type == "group" ? "Groupe créé" : "Aucun message";
    }
    final lastMsg = messages.last;
    return lastMsg.text.length > 50
        ? '${lastMsg.text.substring(0, 50)}...'
        : lastMsg.text;
  }

  // Copy With
  ConversationModel copyWith({
    String? conversationId,
    String? type,
    List<MessageModel>? messages,
    DateTime? lastMessageAt,
  }) {
    return ConversationModel(
      conversationId: conversationId ?? this.conversationId,
      type: type ?? this.type,
      messages: messages ?? this.messages,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    );
  }

  // Add message
  ConversationModel addMessage(MessageModel message) {
    return copyWith(
      messages: [...messages, message],
      lastMessageAt: message.timestamp,
    );
  }

  // Mark all as read
  ConversationModel markAllAsRead() {
    return copyWith(
      messages: messages
          .map((m) => m.from == "me" ? m : m.copyWith(read: true))
          .toList(),
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'conversationId': conversationId,
      'type': type,
      'messages': messages.map((m) => m.toJson()).toList(),
      'lastMessageAt': lastMessageAt.toIso8601String(),
    };
  }

  // Create from JSON
  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      conversationId: json['conversationId'] as String,
      type: json['type'] as String,
      messages: (json['messages'] as List<dynamic>? ?? [])
          .map((m) => MessageModel.fromJson(m as Map<String, dynamic>))
          .toList(),
      lastMessageAt: json['lastMessageAt'] != null
          ? DateTime.parse(json['lastMessageAt'] as String)
          : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConversationModel &&
          runtimeType == other.runtimeType &&
          conversationId == other.conversationId;

  @override
  int get hashCode => conversationId.hashCode;

  @override
  String toString() =>
      'ConversationModel(id: $conversationId, messages: ${messages.length}, unread: $unreadCount)';
}
