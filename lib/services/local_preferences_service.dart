import 'dart:convert';

import 'package:firebase_notes_application/core/constants/storage_keys.dart';
import 'package:firebase_notes_application/models/note.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists lightweight user preferences and per-user note drafts locally
/// using SharedPreferences.
class LocalPreferencesService {
  const LocalPreferencesService(this._preferences);

  final SharedPreferences _preferences;

  bool isOnboardingCompleted() {
    return _preferences.getBool(StorageKeys.onboardingCompleted) ?? false;
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    await _preferences.setBool(StorageKeys.onboardingCompleted, completed);
  }

  ThemeMode getThemeMode() {
    final stored = _preferences.getString(StorageKeys.themeMode);
    switch (stored) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _preferences.setString(StorageKeys.themeMode, mode.name);
  }

  bool isNotesGridLayout() {
    return _preferences.getBool(StorageKeys.notesGridLayout) ?? true;
  }

  Future<void> setNotesGridLayout(bool isGrid) async {
    await _preferences.setBool(StorageKeys.notesGridLayout, isGrid);
  }

  NoteDraft? getNoteDraft(String uid) {
    if (uid.trim().isEmpty) {
      return null;
    }
    final raw = _preferences.getString('${StorageKeys.noteDraftPrefix}$uid');
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final draft = NoteDraft.fromJson(decoded);
      return draft.isEmpty ? null : draft;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveNoteDraft(String uid, NoteDraft draft) async {
    if (uid.trim().isEmpty) {
      return;
    }
    final key = '${StorageKeys.noteDraftPrefix}$uid';
    if (draft.isEmpty) {
      await _preferences.remove(key);
      return;
    }
    await _preferences.setString(key, jsonEncode(draft.toJson()));
  }

  Future<void> clearNoteDraft(String uid) async {
    if (uid.trim().isEmpty) {
      return;
    }
    await _preferences.remove('${StorageKeys.noteDraftPrefix}$uid');
  }

  bool isStarterNotesSeeded(String uid) {
    if (uid.trim().isEmpty) {
      return false;
    }
    return _preferences.getBool('${StorageKeys.starterSeededPrefix}$uid') ??
        false;
  }

  Future<void> setStarterNotesSeeded(String uid) async {
    if (uid.trim().isEmpty) {
      return;
    }
    await _preferences.setBool('${StorageKeys.starterSeededPrefix}$uid', true);
  }
}
