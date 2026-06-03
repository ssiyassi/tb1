import 'package:flutter/material.dart';
import 'screens/main_screen.dart';

void main() {
  runApp(const FinanceApp());
}

class FinanceApp extends StatelessWidget {
  const FinanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Personal Finance Tracker',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// Compatibility wrapper for tests expecting `MyApp`.
class MyApp extends FinanceApp {
  const MyApp({super.key}) : super();
}
