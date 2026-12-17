import 'package:firebase_notes_application/providers/preferences_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Manages whether the user has completed the introductory onboarding flow.
class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() {
    return ref.read(localPreferencesServiceProvider).isOnboardingCompleted();
  }

  Future<void> completeOnboarding() async {
    state = true;
    await ref
        .read(localPreferencesServiceProvider)
        .setOnboardingCompleted(true);
  }

  Future<void> resetOnboarding() async {
    state = false;
    await ref
        .read(localPreferencesServiceProvider)
        .setOnboardingCompleted(false);
  }
}

final onboardingCompletedProvider = NotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);
