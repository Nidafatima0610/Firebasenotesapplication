import 'package:firebase_notes_application/core/utils/validators.dart';
import 'package:firebase_notes_application/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Visual indicator communicating password strength during account creation.
class PasswordStrengthIndicator extends StatelessWidget {
  const PasswordStrengthIndicator({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final strength = AuthValidators.evaluatePasswordStrength(password);
    if (strength == PasswordStrength.empty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final (activeBars, label, color) = switch (strength) {
      PasswordStrength.empty => (0, '', Colors.transparent),
      PasswordStrength.weak => (
        1,
        'Weak — use at least 8 characters with letters & numbers',
        isDark ? AppColors.errorDark : AppColors.errorLight,
      ),
      PasswordStrength.fair => (
        2,
        'Fair — add a symbol or uppercase letter to strengthen',
        isDark ? AppColors.warningDark : AppColors.warningLight,
      ),
      PasswordStrength.strong => (
        3,
        'Strong password',
        isDark ? AppColors.successDark : AppColors.successLight,
      ),
    };

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(3, (index) {
              final filled = index < activeBars;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  height: 5,
                  margin: EdgeInsets.only(right: index < 2 ? 6 : 0),
                  decoration: BoxDecoration(
                    color: filled
                        ? color
                        : theme.colorScheme.outline.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
