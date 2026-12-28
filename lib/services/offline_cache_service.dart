import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class OfflineCacheService {
  static const _kLanguage = 'pref_language';
  static const _kThemeMode = 'pref_theme_mode';
  static const _kSelectedRashi = 'pref_selected_rashi';
  static const _kNotificationsEnabled = 'pref_notifications_enabled';
  static const _kPanchangTime = 'pref_panchang_time';
  static const _kBookmarks = 'cache_bookmarks';

  Future<void> saveJson(String key, Object value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cache_$key', jsonEncode(value));
  }

  Future<dynamic> readJson(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('cache_$key');
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kLanguage) ?? 'hi';
  }

  Future<void> setLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLanguage, lang);
  }

  Future<String> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kThemeMode) ?? 'system';
  }

  Future<void> setThemeMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kThemeMode, mode);
  }

  Future<String> getSelectedRashi() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kSelectedRashi) ?? 'mesha';
  }

  Future<void> setSelectedRashi(String rashiKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSelectedRashi, rashiKey);
  }

  Future<bool> getNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kNotificationsEnabled) ?? true;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kNotificationsEnabled, enabled);
  }

  Future<String> getPanchangTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kPanchangTime) ?? '06:00';
  }

  Future<void> setPanchangTime(String hhmm) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPanchangTime, hhmm);
  }

  Future<List<Map<String, dynamic>>> getLocalBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kBookmarks);
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveLocalBookmarks(List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kBookmarks, jsonEncode(items));
  }
}
