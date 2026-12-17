import 'package:flutter/material.dart';

/// Immutable slide model for the NoteFlow onboarding experience.
@immutable
class OnboardingItem {
  const OnboardingItem({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.accentIcon,
  });

  final String title;
  final String subtitle;
  final String badge;
  final IconData icon;
  final IconData accentIcon;

  static const List<OnboardingItem> pages = [
    OnboardingItem(
      badge: 'CAPTURE CLARITY',
      title: 'A calm space built for your best thinking',
      subtitle: 'Organize ideas, meeting summaries, and daily reflections in a distraction-free workspace designed around focus.',
      icon: Icons.edit_note_rounded,
      accentIcon: Icons.auto_awesome_rounded,
    ),
    OnboardingItem(
      badge: 'CLOUD CONTINUITY',
      title: 'Always in sync, wherever inspiration strikes',
      subtitle: 'Backed by Firebase Authentication and Cloud Firestore so your personal space stays ready across sessions and devices.',
      icon: Icons.cloud_done_rounded,
      accentIcon: Icons.sync_rounded,
    ),
    OnboardingItem(
      badge: 'PRIVATE BY DESIGN',
      title: 'Your notes stay strictly yours',
      subtitle: 'Protected with persistent authenticated sessions, encrypted transport, and instant account recovery whenever you need it.',
      icon: Icons.verified_user_rounded,
      accentIcon: Icons.lock_outline_rounded,
    ),
  ];
}
