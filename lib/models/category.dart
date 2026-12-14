import 'package:flutter/material.dart';

class Category {
  const Category(this.id, this.label, this.icon, this.color);

  final String id;
  final String label;
  final IconData icon;
  final Color color;
}

const expenseCategories = [
  Category('food', 'Food', Icons.restaurant, Color(0xFFE76F51)),
  Category('shopping', 'Shopping', Icons.shopping_bag, Color(0xFF4F46E5)),
  Category('transport', 'Transport', Icons.directions_car, Color(0xFF2A9D8F)),
  Category('housing', 'Housing', Icons.home, Color(0xFF8E7DBE)),
  Category('bills', 'Bills', Icons.receipt_long, Color(0xFFE9A23B)),
  Category('health', 'Health', Icons.favorite, Color(0xFFD1495B)),
  Category('entertainment', 'Fun', Icons.movie, Color(0xFF3A86FF)),
  Category('education', 'Education', Icons.school, Color(0xFF6A994E)),
  Category('other_expense', 'Other', Icons.more_horiz, Color(0xFF777587)),
];

const incomeCategories = [
  Category('salary', 'Salary', Icons.account_balance, Color(0xFF006C49)),
  Category('freelance', 'Freelance', Icons.laptop_mac, Color(0xFF2A9D8F)),
  Category('gift', 'Gift', Icons.card_giftcard, Color(0xFFE76F51)),
  Category('other_income', 'Other', Icons.more_horiz, Color(0xFF777587)),
];

const _unknown = Category('unknown', 'Other', Icons.help_outline, Color(0xFF777587));

Category categoryById(String id) {
  for (final c in [...expenseCategories, ...incomeCategories]) {
    if (c.id == id) return c;
  }
  return _unknown;
}
