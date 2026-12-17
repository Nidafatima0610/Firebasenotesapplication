import 'package:flutter/material.dart';

/// NoteFlow design system palette built around modern indigo, violet, and soft lavender.
abstract final class AppColors {
  // Brand core
  static const Color indigo = Color(0xFF4F46E5);
  static const Color indigoDeep = Color(0xFF3730A3);
  static const Color violet = Color(0xFF7C3AED);
  static const Color lavender = Color(0xFFA78BFA);
  static const Color lavenderSoft = Color(0xFFEDE9FE);
  static const Color lavenderMuted = Color(0xFFF5F3FF);

  // Light surfaces & neutrals
  static const Color lightBackground = Color(0xFFF7F7FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF0EFFA);
  static const Color lightBorder = Color(0xFFE2E0F2);
  static const Color lightTextPrimary = Color(0xFF15162B);
  static const Color lightTextSecondary = Color(0xFF5B5E7B);

  // Dark surfaces & neutrals
  static const Color darkBackground = Color(0xFF0E0F1A);
  static const Color darkSurface = Color(0xFF161829);
  static const Color darkSurfaceElevated = Color(0xFF1E2138);
  static const Color darkBorder = Color(0xFF2B2F4C);
  static const Color darkTextPrimary = Color(0xFFF2F3FA);
  static const Color darkTextSecondary = Color(0xFFA7AAC6);

  // Semantic colors
  static const Color successLight = Color(0xFF0F9D76);
  static const Color successContainerLight = Color(0xFFE6F7F2);
  static const Color successDark = Color(0xFF34D399);
  static const Color successContainerDark = Color(0xFF122C26);

  static const Color warningLight = Color(0xFFD97706);
  static const Color warningContainerLight = Color(0xFFFEF3C7);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color warningContainerDark = Color(0xFF2D2312);

  static const Color errorLight = Color(0xFFDC2626);
  static const Color errorContainerLight = Color(0xFFFEE2E2);
  static const Color errorDark = Color(0xFFF87171);
  static const Color errorContainerDark = Color(0xFF32161B);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [indigo, violet],
  );
}
