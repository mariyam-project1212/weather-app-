import 'package:flutter/material.dart';
import 'home_page.dart';

void main() {
  runApp(const LagoonWeatherApp());
}

class LagoonWeatherApp extends StatelessWidget {
  const LagoonWeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lagoon Weather',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00A8A8),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFE8FCFB),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
        ),
      ),
      home: const HomePage(),
    );
  }
}
