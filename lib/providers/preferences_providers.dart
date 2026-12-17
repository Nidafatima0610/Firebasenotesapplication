import 'package:firebase_notes_application/services/local_preferences_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in [ProviderScope] at app startup with the initialized instance.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in ProviderScope.',
  );
});

/// Provides [LocalPreferencesService] backed by [SharedPreferences].
final localPreferencesServiceProvider = Provider<LocalPreferencesService>((
  ref,
) {
  return LocalPreferencesService(ref.watch(sharedPreferencesProvider));
});
