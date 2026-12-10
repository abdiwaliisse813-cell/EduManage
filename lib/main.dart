import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'services/edu_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = await EduRepository.load();
  runApp(EduManageApp(repository: repository));
}

class EduManageApp extends StatelessWidget {
  const EduManageApp({required this.repository, super.key});

  final EduRepository repository;

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2457D6);
    return MaterialApp(
      title: 'EduManage',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          primary: blue,
          surface: const Color(0xFFF7F9FC),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F9FC),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE9EDF4)),
          ),
        ),
      ),
      home: LoginScreen(repository: repository),
    );
  }
}
