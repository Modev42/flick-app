import 'package:flutter/material.dart';

class AppColors {
  // Ana renkler — Vibrant Violet
  static const Color primary = Color(0xFF7C5CFC);
  static const Color primaryLight = Color(0xFF9B7FFE);
  static const Color primaryDark = Color(0xFF5A3DD4);

  // Arka planlar — Simsiyah değil, derin lacivert-siyah
  static const Color background = Color(0xFF08080F);
  static const Color surface = Color(0xFF0F0F1A);
  static const Color card = Color(0xFF13131F);
  static const Color card2 = Color(0xFF1A1A28);
  static const Color cardBorder = Color(0xFF252535);

  // Yazılar
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8F8FA8);
  static const Color textMuted = Color(0xFF4A4A60);

  // Çizgiler
  static const Color border = Color(0xFF1E1E2E);
  static const Color borderActive = Color(0xFF7C5CFC);

  // Reaksiyonlar
  static const Color heart = Color(0xFFFF3B5C);
  static const Color fire = Color(0xFFFF9500);
  static const Color haha = Color(0xFFFFCC00);
  static const Color star = Color(0xFF7C5CFC);

  // Durum
  static const Color success = Color(0xFF34C759);
  static const Color error = Color(0xFFFF3B5C);
  static const Color warning = Color(0xFFFF9500);

  // Accent
  static const Color accent = Color(0xFFFF3B5C);

  // XP / Puan Sistemi
  static const Color xpGold = Color(0xFFFFD700);
  static const Color xpGlow = Color(0xFFFF9500);

  // Gradient yardımcıları
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF7C5CFC), Color(0xFF5A3DD4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [Color(0xFF0F0F1A), Color(0xFF08080F)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}