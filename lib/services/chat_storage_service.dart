// services/chat_storage_service.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:cactus/cactus.dart';
import '../models/models.dart';

part 'chat_storage_service.g.dart';

// Hive Type Adapter for ChatMessage
@HiveType(typeId: 0)
class ChatMessageHive extends HiveObject {
  @HiveField(0)
  String role;

  @HiveField(1)
  String content;

  ChatMessageHive({required this.role, required this.content});

  // Convert to/from ChatMessage
  ChatMessage toChatMessage() => ChatMessage(role: role, content: content);

  static ChatMessageHive fromChatMessage(ChatMessage msg) =>
      ChatMessageHive(role: msg.role, content: msg.content);
}

// Hive Type Adapter for ChatHistoryItem
@HiveType(typeId: 1)
class ChatHistoryItemHive extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  DateTime createdAt;

  @HiveField(3)
  DateTime lastMessageAt;

  @HiveField(4)
  List<ChatMessageHive> messages;

  ChatHistoryItemHive({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.lastMessageAt,
    required this.messages,
  });

  // Convert to/from ChatHistoryItem
  ChatHistoryItem toChatHistoryItem() => ChatHistoryItem(
    id: id,
    title: title,
    createdAt: createdAt,
    lastMessageAt: lastMessageAt,
    messages: messages.map((m) => m.toChatMessage()).toList(),
  );

  static ChatHistoryItemHive fromChatHistoryItem(ChatHistoryItem item) =>
      ChatHistoryItemHive(
        id: item.id,
        title: item.title,
        createdAt: item.createdAt,
        lastMessageAt: item.lastMessageAt,
        messages: item.messages
            .map((m) => ChatMessageHive.fromChatMessage(m))
            .toList(),
      );
}

class ChatStorageService {
  static const String _chatHistoryBoxName = 'chat_history';
  static Box<ChatHistoryItemHive>? _chatHistoryBox;

  static Future<void> initialize() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ChatMessageHiveAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ChatHistoryItemHiveAdapter());
    }

    // Open boxes
    _chatHistoryBox = await Hive.openBox<ChatHistoryItemHive>(
      _chatHistoryBoxName,
    );
  }

  static Future<void> saveChatHistory(ChatHistoryItem chatItem) async {
    if (_chatHistoryBox == null) await initialize();

    final hiveItem = ChatHistoryItemHive.fromChatHistoryItem(chatItem);
    await _chatHistoryBox!.put(chatItem.id, hiveItem);
  }

  static Future<List<ChatHistoryItem>> getAllChatHistory() async {
    if (_chatHistoryBox == null) await initialize();

    final hiveItems = _chatHistoryBox!.values.toList();
    final chatItems = hiveItems
        .map((item) => item.toChatHistoryItem())
        .toList();

    // Sort by last message time (newest first)
    chatItems.sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));

    return chatItems;
  }

  static Future<void> deleteChatHistory(String id) async {
    if (_chatHistoryBox == null) await initialize();

    await _chatHistoryBox!.delete(id);
  }

  static Future<ChatHistoryItem?> getChatHistory(String id) async {
    if (_chatHistoryBox == null) await initialize();

    final hiveItem = _chatHistoryBox!.get(id);
    return hiveItem?.toChatHistoryItem();
  }

  static Future<void> clearAllHistory() async {
    if (_chatHistoryBox == null) await initialize();

    await _chatHistoryBox!.clear();
  }

  static Future<void> dispose() async {
    await _chatHistoryBox?.close();
    _chatHistoryBox = null;
  }
}
