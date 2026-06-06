import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFF050510);
  static const Color surface = Color(0xFF0D0D2B);
  static const Color cyan = Color(0xFF00F5FF);
  static const Color cyanDim = Color(0xFF00A8B5);
  static const Color purple = Color(0xFF9B59B6);
  static const Color purpleGlow = Color(0xFF6C3483);
  static const Color green = Color(0xFF00FF88);
  static const Color pink = Color(0xFFFF006E);
  static const Color orange = Color(0xFFFF8C00);
  static const Color textPrimary = Color(0xFFE0E0FF);
  static const Color textDim = Color(0xFF6B6B9A);
  static const Color heartbeat = Color(0xFF00FF88);
  static const Color aura = Color(0xFF00F5FF);

  static const Map<String, Color> languageColors = {
    'Dart': Color(0xFF00B4D8),
    'Python': Color(0xFFFFD166),
    'JavaScript': Color(0xFFF4D03F),
    'TypeScript': Color(0xFF3498DB),
    'Java': Color(0xFFE74C3C),
    'Kotlin': Color(0xFF9B59B6),
    'Swift': Color(0xFFFF6B35),
    'Go': Color(0xFF00D4AA),
    'Rust': Color(0xFFE67E22),
    'C++': Color(0xFF2ECC71),
    'C#': Color(0xFF8E44AD),
    'Ruby': Color(0xFFE74C3C),
    'PHP': Color(0xFF9B59B6),
    'HTML': Color(0xFFE67E22),
    'CSS': Color(0xFF3498DB),
    'Shell': Color(0xFF27AE60),
  };

  static Color forLanguage(String lang) =>
      languageColors[lang] ?? const Color(0xFF00F5FF);
}
