import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final String type; // 'income' atau 'expense'
  final IconData icon; // Optional: bisa ditambahkan untuk ikon kategori

  Category({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
  });
}
