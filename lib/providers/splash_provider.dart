import 'dart:async';

import 'package:firebase_notes_application/core/constants/app_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks whether the initial branded splash presentation has completed.
class SplashNotifier extends Notifier<bool> {
  @override
  bool build() {
    final timer = Timer(AppConstants.splashMinDuration, () {
      state = true;
    });
    ref.onDispose(timer.cancel);
    return false;
  }

  void completeNow() {
    state = true;
  }
}

final splashCompletedProvider = NotifierProvider<SplashNotifier, bool>(
  SplashNotifier.new,
);
