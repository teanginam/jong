import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/landing_texts.dart';

class LandingTextsRepository {
  static const _key = 'landing_texts';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<LandingTexts> get() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_key);
    if (raw == null) return LandingTexts.defaults;
    return LandingTexts.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> save(LandingTexts texts) async {
    final prefs = await _prefs;
    await prefs.setString(_key, jsonEncode(texts.toJson()));
  }
}
