import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF7C9885);
  static const Color primaryDark = Color(0xFF4A6350);
  static const Color primaryLight = Color(0xFFE7EDE8);

  static const Color background = Color(0xFFFAF6EF);
  static const Color cardBackground = Colors.white;

  static const Color textPrimary = Color(0xFF1A1A1A);
  static Color textSecondary = Colors.grey.shade600;

  static const List<BoxShadow> cardShadow = [
    BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 4)),
  ];
}
