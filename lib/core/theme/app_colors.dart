import 'package:flutter/material.dart';

class AppColors {
  // Primary - Purple (inspired by Yape)
  static const primary = Color(0xFF5B21B6);
  static const primaryLight = Color(0xFF7C3AED);
  static const primaryDark = Color(0xFF4C1D95);

  // Accent - Green
  static const accent = Color(0xFF10B981);
  static const accentLight = Color(0xFF34D399);
  static const accentDark = Color(0xFF059669);

  // Background (Dark theme)
  static const backgroundDark = Color(0xFF0F0F23);
  static const surfaceDark = Color(0xFF1A1A2E);
  static const cardDark = Color(0xFF16213E);

  // Background (Light theme)
  static const backgroundLight = Color(0xFFF8F9FA);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const cardLight = Color(0xFFFFFFFF);

  // Text
  static const textPrimaryDark = Color(0xFFFFFFFF);
  static const textSecondaryDark = Color(0xFFB0B0B0);
  static const textPrimaryLight = Color(0xFF1A1A2E);
  static const textSecondaryLight = Color(0xFF6B7280);

  // Semantic
  static const income = Color(0xFF10B981);
  static const expense = Color(0xFFEF4444);
  static const transfer = Color(0xFF3B82F6);
  static const warning = Color(0xFFF59E0B);

  // Budget progress
  static const budgetSafe = Color(0xFF10B981);
  static const budgetWarning = Color(0xFFF59E0B);
  static const budgetDanger = Color(0xFFEF4444);

  // Category colors
  static Color fromHex(String hex) {
    return Color(int.parse(hex.replaceFirst('#', '0xFF')));
  }
}
