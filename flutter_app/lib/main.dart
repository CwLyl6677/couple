// lib/main.dart
import 'package:flutter/material.dart';
import 'services/storage_service.dart';
import 'screens/setup_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  runApp(const CoupleLocatorApp());
}

class CoupleLocatorApp extends StatelessWidget {
  const CoupleLocatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '我们在哪',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6B8A),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'PingFang SC',
      ),
      home: StorageService.isLoggedIn ? const HomeScreen() : const SetupScreen(),
    );
  }
}
