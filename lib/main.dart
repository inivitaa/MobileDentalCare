import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const DentalCareApp());
}

class DentalCareApp extends StatelessWidget {
  const DentalCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DentalCare',
      theme: ThemeData(
        primaryColor: const Color(0xFF2563EB),
        scaffoldBackgroundColor: const Color(0xFFEFF6FF),
      ),
      home: const SplashScreen(),
    );
  }
}