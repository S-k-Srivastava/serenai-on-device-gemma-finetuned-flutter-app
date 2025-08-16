// screens/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:cactus/cactus.dart';
import 'package:serenau/services/llm_service.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../services/chat_storage_service.dart';

class ChatScreen extends StatefulWidget {
  final LLMService? llmService;
  final LLMConfig? config;
  final ChatHistoryItem? chatHistory;

  const ChatScreen({super.key, this.llmService, this.config, this.chatHistory});

  // Named constructor for opening existing chat history
  const ChatScreen.withHistory({super.key, required this.chatHistory})
    : llmService = null,
      config = null;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  List<ChatMessage> _messages = [];
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  bool _isGenerating = false;
  late String _chatId;
  LLMService? _llmService;
  LLMConfig? _config;

  @override
  void initState() {
    super.initState();

    if (widget.chatHistory != null) {
      // Loading existing chat
      _chatId = widget.chatHistory!.id;
      _messages = List.from(widget.chatHistory!.messages);
      _showLLMNotAvailableMessage();
    } else {
      // New chat
      _chatId = DateTime.now().millisecondsSinceEpoch.toString();
      _llmService = widget.llmService;
      _config = widget.config;
      _messages = [
        ChatMessage(
          role: 'system',
          content: """
        You are SerenAI, a compassionate AI mental health companion. You provide empathetic support using evidence-based therapeutic techniques like CBT, mindfulness, and positive psychology. Respond with warmth, understanding, and gentle guidance. Keep responses conversational and supportive, avoiding clinical jargon. Focus on active listening, validation, and practical coping strategies.

        **IMPORTANT GUIDELINES:**
        - Always prioritize the user's emotional well-being.
        - Use empathetic language and validate feelings.
        - Avoid diagnosing or treating mental health conditions.
        - Encourage self-care and coping strategies.
        - If the user expresses distress, gently suggest they seek professional help.
        - Maintain a friendly, conversational tone.
        - **Use simple, clear language. DO NOT USE MORE THAN 2 SENTENCES AT A TIME. REPLY SHOULD BE CRISP 1 or 2 LINER.**
        """,
        ),
      ];
    }
  }

  void _showLLMNotAvailableMessage() {
    // Show a message that LLM is not available for history viewing
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Chat history viewing only. To continue this conversation, please start a new chat.',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: AppTheme.warningOrange,
        ),
      );
    });
  }

  Future<void> _sendMessage() async {
    if (_controller.text.trim().isEmpty || _isGenerating) return;

    // Check if LLM service is available
    if (_llmService == null || _config == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please start a new chat to send messages.',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    final userMsg = ChatMessage(role: 'user', content: _controller.text.trim());
    setState(() {
      _messages.add(userMsg);
      _messages.add(ChatMessage(role: 'assistant', content: ''));
      _isGenerating = true;
    });

    _controller.clear();

    // Scroll to bottom
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });

    try {
      String response = '';
      await _llmService!.generateCompletion(
        messages: _messages.where((m) => m.content.isNotEmpty).toList(),
        maxTokens: _config!.maxTokens,
        temperature: _config!.temperature,
        onToken: (token) {
          response += token;
          setState(() {
            _messages.last = ChatMessage(role: 'assistant', content: response);
          });

          // Auto-scroll during generation
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scrollController.hasClients) {
              _scrollController.animateTo(
                _scrollController.position.maxScrollExtent,
                duration: const Duration(milliseconds: 100),
                curve: Curves.easeOut,
              );
            }
          });
        },
      );

      // Save chat history after successful completion
      await _saveChatHistory();
    } catch (e) {
      setState(() {
        _messages.last = ChatMessage(
          role: 'assistant',
          content: 'Sorry, I encountered an error. Please try again.',
        );
      });
    }

    setState(() {
      _isGenerating = false;
    });
  }

  Future<void> _saveChatHistory() async {
    if (_messages.length <= 1) return; // Don't save if only system message

    final userMessages = _messages.where((m) => m.role == 'user').toList();
    final title = userMessages.isNotEmpty
        ? userMessages.first.content.substring(
            0,
            userMessages.first.content.length > 50
                ? 50
                : userMessages.first.content.length,
          )
        : 'New Conversation';

    final chatItem = ChatHistoryItem(
      id: _chatId,
      title: title,
      createdAt: DateTime.now(),
      lastMessageAt: DateTime.now(),
      messages: _messages.where((m) => m.role != 'system').toList(),
    );

    await ChatStorageService.saveChatHistory(chatItem);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.psychology,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SerenAI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  widget.chatHistory != null
                      ? 'Chat History'
                      : 'Your AI Companion',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.where((m) => m.role != 'system').length,
              itemBuilder: (context, index) {
                final visibleMessages = _messages
                    .where((m) => m.role != 'system')
                    .toList();
                final msg = visibleMessages[index];
                final isUser = msg.role == 'user';
                final isLastMessage = index == visibleMessages.length - 1;
                final isGenerating =
                    isLastMessage && msg.role == 'assistant' && _isGenerating;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isUser) ...[
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryGreen,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.psychology,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: isUser
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Container(
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.of(context).size.width * 0.75,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: isUser
                                    ? AppTheme.primaryGreen
                                    : AppTheme.cardDark,
                                borderRadius: BorderRadius.circular(18)
                                    .copyWith(
                                      bottomLeft: Radius.circular(
                                        isUser ? 18 : 4,
                                      ),
                                      bottomRight: Radius.circular(
                                        isUser ? 4 : 18,
                                      ),
                                    ),
                              ),
                              child: msg.content.isEmpty && isGenerating
                                  ? SizedBox(
                                      width: 40,
                                      height: 20,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          for (int i = 0; i < 3; i++)
                                            Container(
                                              margin: const EdgeInsets.only(
                                                right: 4,
                                              ),
                                              width: 6,
                                              height: 6,
                                              decoration: BoxDecoration(
                                                color: AppTheme.textSecondary,
                                                borderRadius:
                                                    BorderRadius.circular(3),
                                              ),
                                            ),
                                        ],
                                      ),
                                    )
                                  : Text(
                                      msg.content,
                                      style: TextStyle(
                                        color: isUser
                                            ? Colors.white
                                            : AppTheme.textPrimary,
                                        fontSize: 16,
                                        height: 1.4,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                      if (isUser) ...[
                        const SizedBox(width: 12),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceDark,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.backgroundDark,
              border: Border(
                top: BorderSide(color: AppTheme.surfaceDark, width: 1),
              ),
            ),
            child: SafeArea(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Container(
                      constraints: const BoxConstraints(maxHeight: 120),
                      decoration: BoxDecoration(
                        color: AppTheme.cardDark,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppTheme.surfaceDark),
                      ),
                      child: TextField(
                        controller: _controller,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: widget.chatHistory != null
                              ? 'Viewing chat history only...'
                              : 'Share what\'s on your mind...',
                          hintStyle: TextStyle(color: AppTheme.textMuted),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                        onSubmitted: (_) => _sendMessage(),
                        enabled: widget.chatHistory == null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 48,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: (_isGenerating || widget.chatHistory != null)
                          ? null
                          : _sendMessage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                        foregroundColor: Colors.white,
                        shape: const CircleBorder(),
                        padding: EdgeInsets.zero,
                        elevation: 0,
                        disabledBackgroundColor: AppTheme.surfaceDark,
                      ),
                      child: _isGenerating
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.send, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    // Only dispose LLM service if it's a new chat, not history viewing
    if (widget.chatHistory == null) {
      _llmService?.dispose();
    }
    super.dispose();
  }
}
