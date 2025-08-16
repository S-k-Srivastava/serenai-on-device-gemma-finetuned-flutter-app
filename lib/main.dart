// main.dart
import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'services/chat_storage_service.dart';
import 'screens/model_selection_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ChatStorageService.initialize();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SerenAI - Mental Health AI',
      theme: AppTheme.darkTheme,
      home: ModelSelectionScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
