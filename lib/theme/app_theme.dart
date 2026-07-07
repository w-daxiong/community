import 'package:flutter/material.dart';

class AppColors {
  // 主色调
  static const Color coral = Color(0xFFFF6B6B);
  static const Color coralLight = Color(0xFFFF9A8B);
  static const Color indigo = Color(0xFF6366F1);
  static const Color indigoLight = Color(0xFF8B8FFF);

  // 背景
  static const Color white = Color(0xFFFFFFFF);
  static const Color bgSoft = Color(0xFFF6F7F8);
  static const Color bgBorder = Color(0xFFF3F4F6);

  // 文字
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color textDisabled = Color(0xFFD1D5DB);

  // 语义色
  static const Color success = Color(0xFF22C55E);
  static const Color border = Color(0xFFE5E7EB);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.coral,
      background: AppColors.white,
    ),
    scaffoldBackgroundColor: AppColors.white,
    useMaterial3: true,
  );
}