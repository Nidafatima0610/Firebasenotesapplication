import 'package:firebase_notes_application/core/constants/app_constants.dart';
import 'package:firebase_notes_application/core/utils/responsive.dart';
import 'package:firebase_notes_application/theme/app_colors.dart';
import 'package:firebase_notes_application/widgets/gradient_backdrop.dart';
import 'package:firebase_notes_application/widgets/noteflow_logo.dart';
import 'package:flutter/material.dart';

/// Responsive authentication layout container with an elevated rounded card
/// on compact/tablet viewports and an editorial split layout on wide screens.
class AuthCardShell extends StatelessWidget {
  const AuthCardShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.footer,
    this.topAction,
    this.headerIcon,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? footer;
  final Widget? topAction;
  final IconData? headerIcon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = Responsive.isWide(context);
    final isCompact = Responsive.isCompact(context);

    final cardContent = Container(
      constraints: const BoxConstraints(
        maxWidth: AppConstants.maxAuthCardWidth,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.75),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.indigoDeep.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.24 : 0.08,
            ),
            blurRadius: 36,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      padding: EdgeInsets.all(isCompact ? 24 : 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (topAction != null) ...[
            Align(alignment: Alignment.centerLeft, child: topAction),
            const SizedBox(height: 12),
          ],
          if (!isWide) ...[
            const NoteFlowLogo(size: 44, showWordmark: true),
            const SizedBox(height: 22),
          ] else if (headerIcon != null) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  headerIcon,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 18),
          ],
          Text(title, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(subtitle, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 24),
          child,
          if (footer != null) ...[const SizedBox(height: 20), footer!],
        ],
      ),
    );

    return Scaffold(
      body: GradientBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: Responsive.pagePadding(context),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxContentWidth,
                ),
                child: isWide
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 48),
                              child: _WideBrandShowcase(),
                            ),
                          ),
                          cardContent,
                        ],
                      )
                    : Center(child: cardContent),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WideBrandShowcase extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const NoteFlowLogo(size: 56, showWordmark: true),
        const SizedBox(height: 24),
        Text(
          AppConstants.tagline,
          style: theme.textTheme.displaySmall?.copyWith(height: 1.15),
        ),
        const SizedBox(height: 16),
        Text(
          'Capture structured thoughts, keep ideas organized, and pick up seamlessly from anywhere with Firebase-backed sync.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: const [
            _FeaturePill(icon: Icons.bolt_rounded, label: 'Instant Cloud Sync'),
            _FeaturePill(
              icon: Icons.lock_outline_rounded,
              label: 'Persistent Sessions',
            ),
            _FeaturePill(
              icon: Icons.palette_outlined,
              label: 'Light & Dark Modes',
            ),
          ],
        ),
      ],
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.7),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text(label, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}
