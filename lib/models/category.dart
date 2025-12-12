import 'package:flutter/material.dart';

class TransactionCategory {
  final String name;
  final IconData icon;
  final Color color;

  const TransactionCategory({
    required this.name,
    required this.icon,
    required this.color,
  });
}

class Categories {
  static const List<TransactionCategory> all = [
    TransactionCategory(
      name: 'Food',
      icon: Icons.restaurant,
      color: Color(0xFFFF6B6B),
    ),
    TransactionCategory(
      name: 'Shopping',
      icon: Icons.shopping_bag,
      color: Color(0xFF4ECDC4),
    ),
    TransactionCategory(
      name: 'Transport',
      icon: Icons.directions_car,
      color: Color(0xFF45B7D1),
    ),
    TransactionCategory(
      name: 'Entertainment',
      icon: Icons.movie,
      color: Color(0xFFF7DC6F),
    ),
    TransactionCategory(
      name: 'Bills',
      icon: Icons.receipt_long,
      color: Color(0xFFBB8FCE),
    ),
    TransactionCategory(
      name: 'Health',
      icon: Icons.local_hospital,
      color: Color(0xFF58D68D),
    ),
    TransactionCategory(
      name: 'Other',
      icon: Icons.more_horiz,
      color: Color(0xFF85929E),
    ),
  ];

  static TransactionCategory getByName(String name) {
    return all.firstWhere((cat) => cat.name == name, orElse: () => all.last);
  }

  static List<String> get names => all.map((c) => c.name).toList();
}
