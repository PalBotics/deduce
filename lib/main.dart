import 'package:flutter/material.dart';
import 'package:deduce/theme.dart';
import 'package:deduce/screens/home_screen.dart';

void main() {
  runApp(const DeduceApp());
}

class DeduceApp extends StatelessWidget {
  const DeduceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Deduce - Clue Game Tracker',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
