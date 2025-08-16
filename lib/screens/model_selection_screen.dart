// screens/model_selection_screen.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import 'download_screen.dart';
import 'chat_history_screen.dart';

class ModelSelectionScreen extends StatefulWidget {
  const ModelSelectionScreen({super.key});

  @override
  State<ModelSelectionScreen> createState() => _ModelSelectionScreenState();
}

class _ModelSelectionScreenState extends State<ModelSelectionScreen> {
  ModelInfo? selectedModel;
  bool showAdvancedSettings = false;
  int contextSize = 2048;
  int gpuLayers = 30;
  int threads = 16;

  final List<ModelInfo> availableModels = [
    ModelInfo(
      displayName: 'Gemma 3 Mental Health (270M - Quantized)',
      storeName: 'gemma-3-finetune.BF16.gguf',
      hfUrl:
          'https://huggingface.co/Skshackster/gemma3-270m-mental-health-fine-tuned-gguf/resolve/main/gemma-3-finetune.BF16.gguf',
    ),
    ModelInfo(
      displayName: 'Gemma 3 Mental Health (1B - Quantized)',
      storeName: 'gemma-3-q8.gguf',
      hfUrl:
          'https://huggingface.co/Skshackster/gemma3-1b-mental-health-fine-tuned-gguf/resolve/main/gemma-3-q8.gguf',
    ),
    ModelInfo(
      displayName: 'Gemma 3 Mental Health (1B)',
      storeName: 'gemma3-1b-mental-health.gguf',
      hfUrl:
          'https://huggingface.co/Skshackster/gemma3-1b-mental-health-fine-tuned-gguf/resolve/main/gemma3-1b-mental-health.gguf',
    ),
    ModelInfo(
      displayName: 'Gemma 3 Raw (1B - Quantized)',
      storeName: 'gemma-3-1b-it-UD-Q6_K_XL.gguf',
      hfUrl:
          'https://huggingface.co/unsloth/gemma-3-1b-it-GGUF/resolve/main/gemma-3-1b-it-UD-Q6_K_XL.gguf',
    ),
  ];

  void _navigateToDownload() {
    if (selectedModel == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DownloadScreen(
          model: selectedModel!,
          contextSize: contextSize,
          threads: threads,
        ),
      ),
    );
  }

  void _navigateToChatHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ChatHistoryScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundDark,
        elevation: 0,
        title: const Text(
          'SerenAI',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.history, color: AppTheme.primaryGreen),
            onPressed: _navigateToChatHistory,
            tooltip: 'Chat History',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              const Text(
                'Select Model',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose an AI model to start your mental health journey',
                style: TextStyle(fontSize: 16, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 48),

              // Model Selection Dropdown
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.surfaceDark),
                ),
                child: DropdownButtonFormField<ModelInfo>(
                  initialValue: selectedModel,
                  decoration: InputDecoration(
                    labelText: 'AI Model',
                    labelStyle: TextStyle(color: AppTheme.primaryGreen),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.only(
                      left: 20,
                      right: 50,
                      top: 20,
                      bottom: 20,
                    ),
                  ),
                  dropdownColor: AppTheme.cardDark,
                  style: const TextStyle(color: Colors.white),
                  isExpanded: true,
                  icon: Container(
                    margin: const EdgeInsets.only(right: 12),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: AppTheme.primaryGreen,
                      size: 24,
                    ),
                  ),
                  selectedItemBuilder: (BuildContext context) {
                    return availableModels.map<Widget>((ModelInfo model) {
                      return Container(
                        alignment: Alignment.centerLeft,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                model.displayName,
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (model.isDownloaded)
                              Container(
                                margin: const EdgeInsets.only(left: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.successGreen,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Downloaded',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    }).toList();
                  },
                  items: availableModels.map((model) {
                    return DropdownMenuItem(
                      value: model,
                      child: Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(minHeight: 50),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              model.displayName,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (model.isDownloaded) ...[
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.successGreen,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Downloaded',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedModel = value;
                    });
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Advanced Settings Toggle
              GestureDetector(
                onTap: () {
                  setState(() {
                    showAdvancedSettings = !showAdvancedSettings;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.surfaceDark),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.tune, color: AppTheme.primaryGreen, size: 20),
                      const SizedBox(width: 12),
                      const Text(
                        'Advanced Settings',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        showAdvancedSettings
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: AppTheme.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),

              // Advanced Settings Panel
              if (showAdvancedSettings) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.surfaceDark),
                  ),
                  child: Column(
                    children: [
                      _buildSlider('Context Size', contextSize, 1024, 8192, (
                        value,
                      ) {
                        setState(() {
                          contextSize = value.round();
                        });
                      }),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 60),

              // Continue Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: selectedModel != null ? _navigateToDownload : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                    disabledBackgroundColor: AppTheme.surfaceDark,
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSlider(
    String label,
    int value,
    int min,
    int max,
    Function(double) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppTheme.primaryGreen,
              inactiveTrackColor: AppTheme.surfaceDark,
              thumbColor: AppTheme.primaryGreen,
              overlayColor: AppTheme.primaryGreen.withOpacity(0.1),
            ),
            child: Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
