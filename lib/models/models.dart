// models/models.dart
import 'package:cactus/cactus.dart';

class ModelInfo {
  final String displayName;
  final String storeName;
  final String hfUrl;
  final bool isDownloaded;

  ModelInfo({
    required this.displayName,
    required this.storeName,
    required this.hfUrl,
    this.isDownloaded = false,
  });
}

class ChatHistoryItem {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime lastMessageAt;
  final List<ChatMessage> messages;

  ChatHistoryItem({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.lastMessageAt,
    required this.messages,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'createdAt': createdAt.toIso8601String(),
      'lastMessageAt': lastMessageAt.toIso8601String(),
      'messages': messages
          .map((m) => {'role': m.role, 'content': m.content})
          .toList(),
    };
  }

  factory ChatHistoryItem.fromJson(Map<String, dynamic> json) {
    return ChatHistoryItem(
      id: json['id'],
      title: json['title'],
      createdAt: DateTime.parse(json['createdAt']),
      lastMessageAt: DateTime.parse(json['lastMessageAt']),
      messages: (json['messages'] as List)
          .map((m) => ChatMessage(role: m['role'], content: m['content']))
          .toList(),
    );
  }
}
