// screens/download_screen.dart
import 'package:flutter/material.dart';
import 'package:serenau/services/llm_service.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import 'chat_history_screen.dart';

class DownloadScreen extends StatefulWidget {
  final ModelInfo model;
  final int contextSize;
  final int threads;

  const DownloadScreen({
    super.key,
    required this.model,
    required this.contextSize,
    required this.threads,
  });

  @override
  State<DownloadScreen> createState() => _DownloadScreenState();
}

class _DownloadScreenState extends State<DownloadScreen>
    with TickerProviderStateMixin {
  double downloadProgress = 0.0;
  String currentStatus = 'Initializing download...';
  bool isCancelled = false;
  late AnimationController _progressController;
  late LLMService _llmService;
  late LLMConfig _config;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _llmService = LLMServiceFactory.createService();
    _config = LLMConfig(contextSize: widget.contextSize, temperature: 0);

    _startDownloadOrLoadIfPresent();
  }

  void _startDownloadOrLoadIfPresent() async {
    try {
      await _llmService.downloadModel(
        modelUrl: widget.model.hfUrl,
        onProgress: (progress, status, isError) {
          if (mounted && !isCancelled) {
            setState(() {
              downloadProgress = progress ?? 0.0;
              currentStatus = status;
            });

            if (progress != null) {
              _progressController.animateTo(progress);
            }
          }
        },
      );
      _initializeModel();
    } catch (e) {
      if (mounted) {
        setState(() {
          currentStatus = 'Download failed: $e';
        });
      }
    }
  }

  void _initializeModel() async {
    if (isCancelled) return;

    setState(() {
      currentStatus = 'Initializing model...';
    });

    try {
      if (widget.model.isDownloaded) {
        await _llmService.downloadModel(
          modelUrl: widget.model.hfUrl,
          onProgress: (progress, status, isError) {
            if (mounted && !isCancelled) {
              setState(() {
                currentStatus = status.isEmpty ? 'Loading model...' : status;
              });
            }
          },
        );
      }

      await _llmService.initializeModel(
        modelInfo: widget.model,
        contextSize: _config.contextSize,
      );

      if (mounted && !isCancelled) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ChatHistoryScreen(llmService: _llmService, config: _config),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          currentStatus = 'Initialization failed: $e';
        });
      }
    }
  }

  void _cancelDownload() {
    setState(() {
      isCancelled = true;
    });
    _llmService.dispose();
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _progressController.dispose();
    if (isCancelled) {
      _llmService.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isComplete = downloadProgress >= 1.0;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.surfaceDark),
                ),
                child: Column(
                  children: [
                    Icon(
                      isComplete ? Icons.check_circle : Icons.download,
                      color: isComplete
                          ? AppTheme.successGreen
                          : AppTheme.primaryGreen,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.model.displayName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currentStatus,
                      style: TextStyle(
                        fontSize: 16,
                        color: AppTheme.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Only show progress section if not complete
              if (!isComplete) ...[
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Progress',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '${(downloadProgress * 100).toInt()}%',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: downloadProgress,
                          backgroundColor: AppTheme.surfaceDark,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppTheme.primaryGreen,
                          ),
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Cancel button only when not complete
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _cancelDownload,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.errorRed,
                      side: BorderSide(color: AppTheme.errorRed),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Cancel Download',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ] else ...[
                // Show completion message when done
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.successGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppTheme.successGreen.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: AppTheme.successGreen,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Download completed successfully!',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.successGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
