import 'package:firebase_notes_application/providers/auth_providers.dart';
import 'package:firebase_notes_application/providers/onboarding_provider.dart';
import 'package:firebase_notes_application/providers/splash_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bridges Riverpod auth, onboarding, and splash state changes to GoRouter's
/// `refreshListenable` so navigation redirects reactively.
class RouterRefreshNotifier extends ChangeNotifier {
  RouterRefreshNotifier(Ref ref) {
    _subscriptions = [
      ref.listen(authStateProvider, (_, _) => notifyListeners()),
      ref.listen(onboardingCompletedProvider, (_, _) => notifyListeners()),
      ref.listen(splashCompletedProvider, (_, _) => notifyListeners()),
    ];
  }

  late final List<ProviderSubscription<dynamic>> _subscriptions;

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.close();
    }
    super.dispose();
  }
}
