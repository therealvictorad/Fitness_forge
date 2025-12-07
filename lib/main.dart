import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'theme/theme.dart';

void main() {
  runApp(const FitnessForgeApp());
}

class FitnessForgeApp extends StatelessWidget {
  const FitnessForgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fitness Forge',
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    
    );
  }
}
