import 'package:firebase_notes_application/app.dart';
import 'package:firebase_notes_application/core/firebase/firebase_initializer.dart';
import 'package:firebase_notes_application/providers/firebase_providers.dart';
import 'package:firebase_notes_application/providers/preferences_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final results = await Future.wait([
    FirebaseInitializer.initialize(),
    SharedPreferences.getInstance(),
  ]);

  final firebaseStatus = results[0] as FirebaseInitStatus;
  final sharedPreferences = results[1] as SharedPreferences;

  runApp(
    ProviderScope(
      overrides: [
        firebaseInitStatusProvider.overrideWithValue(firebaseStatus),
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const NoteFlowApp(),
    ),
  );
}
