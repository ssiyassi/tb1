import 'package:flutter/material.dart';
import './screens/home_form.dart';

void main() {
  runApp(const PersonalFinanceApp());
}

class PersonalFinanceApp extends StatelessWidget {
  const PersonalFinanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Personal Finance Tracker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: false, // Menggunakan Material 2 agar sesuai style request
      ),
      home: HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
