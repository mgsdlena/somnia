// lib/main.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

// JALUR FIX: Menggunakan 'provider' sesuai nama folder di laptopmu
import 'package:somnia/provider/sleep_provider.dart';
import 'package:somnia/screens/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Menyalakan Hive untuk database lokal HP
  await Hive.initFlutter();
  
  final sleepProvider = SleepProvider();
  await sleepProvider.initStorage();

  runApp(
    ChangeNotifierProvider<SleepProvider>.value(
      value: sleepProvider,
      child: const SomniaApp(),
    ),
  );
}

class SomniaApp extends StatelessWidget {
  const SomniaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Somnia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0F0E17), // Latar belakang malam
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E1B4B),
          brightness: Brightness.dark,       
        ),
      ),
      home: const MainNavigationScreen(),
    );
  }
}