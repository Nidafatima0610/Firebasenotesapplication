import 'package:flutter/material.dart';

/// Supported NoteFlow categories with subtle light/dark visual palettes.
enum NoteCategory {
  personal(
    label: 'Personal',
    icon: Icons.person_outline_rounded,
    lightBackground: Color(0xFFEDE9FE),
    lightForeground: Color(0xFF5B21B6),
    darkBackground: Color(0xFF2B224D),
    darkForeground: Color(0xFFD8B4FE),
  ),
  work(
    label: 'Work',
    icon: Icons.work_outline_rounded,
    lightBackground: Color(0xFFE0E7FF),
    lightForeground: Color(0xFF3730A3),
    darkBackground: Color(0xFF212652),
    darkForeground: Color(0xFFA5B4FC),
  ),
  study(
    label: 'Study',
    icon: Icons.menu_book_rounded,
    lightBackground: Color(0xFFE0F2FE),
    lightForeground: Color(0xFF0369A1),
    darkBackground: Color(0xFF172E44),
    darkForeground: Color(0xFF7DD3FC),
  ),
  ideas(
    label: 'Ideas',
    icon: Icons.lightbulb_outline_rounded,
    lightBackground: Color(0xFFFEF3C7),
    lightForeground: Color(0xFFB45309),
    darkBackground: Color(0xFF332613),
    darkForeground: Color(0xFFFCD34D),
  ),
  important(
    label: 'Important',
    icon: Icons.flag_outlined,
    lightBackground: Color(0xFFFEE2E2),
    lightForeground: Color(0xFFB91C1C),
    darkBackground: Color(0xFF38191D),
    darkForeground: Color(0xFFFCA5A5),
  ),
  other(
    label: 'Other',
    icon: Icons.label_outline_rounded,
    lightBackground: Color(0xFFF1F5F9),
    lightForeground: Color(0xFF475569),
    darkBackground: Color(0xFF23283D),
    darkForeground: Color(0xFFCBD5E1),
  );

  const NoteCategory({
    required this.label,
    required this.icon,
    required this.lightBackground,
    required this.lightForeground,
    required this.darkBackground,
    required this.darkForeground,
  });

  final String label;
  final IconData icon;
  final Color lightBackground;
  final Color lightForeground;
  final Color darkBackground;
  final Color darkForeground;

  Color backgroundFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkBackground : lightBackground;

  Color foregroundFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkForeground : lightForeground;

  static NoteCategory fromName(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return NoteCategory.personal;
    }
    final normalized = raw.trim().toLowerCase();
    return NoteCategory.values.firstWhere(
      (category) =>
          category.name == normalized ||
          category.label.toLowerCase() == normalized,
      orElse: () => NoteCategory.other,
    );
  }
}
