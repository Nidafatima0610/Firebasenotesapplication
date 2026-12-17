import 'package:firebase_notes_application/core/constants/app_constants.dart';
import 'package:firebase_notes_application/core/utils/responsive.dart';
import 'package:firebase_notes_application/models/onboarding_item.dart';
import 'package:firebase_notes_application/providers/onboarding_provider.dart';
import 'package:firebase_notes_application/theme/app_colors.dart';
import 'package:firebase_notes_application/widgets/gradient_backdrop.dart';
import 'package:firebase_notes_application/widgets/noteflow_button.dart';
import 'package:firebase_notes_application/widgets/noteflow_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Multi-page onboarding walkthrough introducing NoteFlow's core capabilities.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    await ref.read(onboardingCompletedProvider.notifier).completeOnboarding();
  }

  Future<void> _handleNext() async {
    final isLastPage = _currentPage == OnboardingItem.pages.length - 1;
    if (isLastPage) {
      await _completeOnboarding();
      return;
    }

    await _pageController.nextPage(
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pages = OnboardingItem.pages;
    final isLastPage = _currentPage == pages.length - 1;

    return Scaffold(
      body: GradientBackdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: Responsive.pagePadding(context),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const NoteFlowLogo(size: 38, showWordmark: true),
                        AnimatedOpacity(
                          opacity: isLastPage ? 0.0 : 1.0,
                          duration: const Duration(milliseconds: 200),
                          child: TextButton(
                            onPressed: isLastPage ? null : _completeOnboarding,
                            child: const Text('Skip'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: pages.length,
                        onPageChanged: (index) {
                          setState(() => _currentPage = index);
                        },
                        itemBuilder: (context, index) {
                          return _OnboardingSlide(item: pages[index]);
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(pages.length, (index) {
                        final selected = index == _currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: selected ? 28 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: selected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outline,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 24),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppConstants.maxAuthCardWidth,
                      ),
                      child: NoteFlowButton(
                        label: isLastPage ? 'Get Started' : 'Continue',
                        icon: isLastPage
                            ? Icons.arrow_forward_rounded
                            : Icons.chevron_right_rounded,
                        onPressed: _handleNext,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.item});

  final OnboardingItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compactHeight = constraints.maxHeight < 460;
        final illustrationSize = compactHeight ? 132.0 : 188.0;

        return Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: illustrationSize,
                  height: illustrationSize,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              AppColors.darkSurfaceElevated,
                              const Color(0xFF282356),
                            ]
                          : [AppColors.lavenderSoft, const Color(0xFFE0E7FF)],
                    ),
                    borderRadius: BorderRadius.circular(44),
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.22),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.indigo.withValues(
                          alpha: isDark ? 0.22 : 0.12,
                        ),
                        blurRadius: 34,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        item.icon,
                        size: illustrationSize * 0.44,
                        color: theme.colorScheme.primary,
                      ),
                      Positioned(
                        top: illustrationSize * 0.14,
                        right: illustrationSize * 0.14,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.colorScheme.outline.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                          child: Icon(
                            item.accentIcon,
                            size: 18,
                            color: AppColors.violet,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: compactHeight ? 24 : 36),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    item.badge,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  item.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Text(
                    item.subtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
