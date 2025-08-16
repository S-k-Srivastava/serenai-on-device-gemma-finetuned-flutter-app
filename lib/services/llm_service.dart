// services/llm_service.dart
import 'package:cactus/cactus.dart';
import 'package:serenau/models/models.dart';

abstract class LLMService {
  Future<void> downloadModel({
    required String modelUrl,
    required Function(double?, String, bool) onProgress,
  });

  Future<void> initializeModel({
    required ModelInfo modelInfo,
    required int contextSize,
  });

  Future<void> generateCompletion({
    required List<ChatMessage> messages,
    required int maxTokens,
    required double temperature,
    required Function(String) onToken,
  });

  void dispose();
  bool get isInitialized;
}

class LLMConfig {
  final int contextSize;
  final int maxTokens;
  final double temperature;

  LLMConfig({
    this.contextSize = 2048,
    this.maxTokens = 100,
    this.temperature = 0.0,
  });
}
// services/llm_service.dart

// ... (Your other classes like LLMService, LLMConfig remain the same) ...

class CactusLLMService implements LLMService {
  CactusLM? _lm;
  bool _isInitialized = false;

  static const List<String> _stopSequences = [
    '<end_of_turn>',
    '</end_of_turn>',
    '<|end_of_turn|>',
    '<|endoftext|>',
    '<|im_end|>',
    '<eos>',
    '[END]',
    '[/INST]',
  ];

  // --- NEW: REGEX FOR ALLOWED CHARACTERS ---
  // This RegEx defines the set of characters we consider valid.
  // It includes English alphanumeric chars, whitespace, and common punctuation/symbols.
  // Generation will stop if a token contains any character NOT in this set.
  static final RegExp _allowedCharsRegex = RegExp(
    r"""^[a-zA-Z0-9\s.,!?"'\'':;()\[\]{}_\-<>/*`~@#$%^&|=+]+$""",
  );

  @override
  Future<void> downloadModel({
    required String modelUrl,
    required Function(double?, String, bool) onProgress,
  }) async {
    _lm = CactusLM();
    await _lm!.download(modelUrl: modelUrl, onProgress: onProgress);
  }

  @override
  Future<void> initializeModel({
    required int contextSize,
    required ModelInfo modelInfo,
  }) async {
    if (_lm == null) {
      throw Exception('Model must be downloaded before initialization');
    }
    await _lm!.init(
      modelFilename: modelInfo.storeName,
      contextSize: contextSize,
    );
    _isInitialized = true;
  }

  @override
  Future<void> generateCompletion({
    required List<ChatMessage> messages,
    required int maxTokens,
    required double temperature,
    required Function(String) onToken,
  }) async {
    if (!_isInitialized || _lm == null) {
      throw Exception(
        'Model must be initialized before generating completions',
      );
    }

    final responseBuffer = StringBuffer();

    await _lm!.completion(
      messages,
      maxTokens: maxTokens,
      temperature: temperature,
      stopSequences: _stopSequences,
      onToken: (String token) {
        // --- NEW: CHECK FOR DISALLOWED CHARACTERS ---
        // If the token contains any characters not in our RegEx, stop.
        if (!_allowedCharsRegex.hasMatch(token)) {
          return false; // Stop generation
        }
        // --------------------------------------------

        // Add the new token to our buffer for stop sequence checking.
        responseBuffer.write(token);
        final currentResponse = responseBuffer.toString();

        // Check 1: Stop if a full stop sequence is detected.
        for (final sequence in _stopSequences) {
          if (currentResponse.endsWith(sequence)) {
            return false; // Stop generation
          }
        }

        // All checks passed, forward the valid token to the UI.
        onToken(token);
        return true; // Continue generation
      },
    );
  }

  @override
  void dispose() {
    _lm?.dispose();
    _lm = null;
    _isInitialized = false;
  }

  @override
  bool get isInitialized => _isInitialized;
}

class LLMServiceFactory {
  static LLMService createService({String provider = 'cactus'}) {
    switch (provider.toLowerCase()) {
      case 'cactus':
        return CactusLLMService();
      default:
        return CactusLLMService();
    }
  }
}
