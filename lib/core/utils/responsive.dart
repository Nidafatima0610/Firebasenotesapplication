import 'package:firebase_notes_application/core/constants/app_constants.dart';
import 'package:flutter/widgets.dart';

/// Responsive screen size helpers for mobile, tablet, and desktop layouts.
abstract final class Responsive {
  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppConstants.tabletBreakpoint;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= AppConstants.desktopBreakpoint;

  static EdgeInsets pagePadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= AppConstants.desktopBreakpoint) {
      return const EdgeInsets.symmetric(horizontal: 40, vertical: 32);
    }
    if (width >= AppConstants.tabletBreakpoint) {
      return const EdgeInsets.symmetric(horizontal: 32, vertical: 24);
    }
    return const EdgeInsets.symmetric(horizontal: 20, vertical: 16);
  }
}
