import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/keyword.dart';

class KeywordRepository {
  static const _key = 'keywords';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<List<Keyword>> getAll() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Keyword.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAll(List<Keyword> keywords) async {
    final prefs = await _prefs;
    final json = jsonEncode(keywords.map((k) => k.toJson()).toList());
    await prefs.setString(_key, json);
  }

  Future<void> save(Keyword keyword) async {
    final all = await getAll();
    final idx = all.indexWhere((k) => k.id == keyword.id);
    if (idx == -1) {
      all.add(keyword);
    } else {
      all[idx] = keyword;
    }
    await saveAll(all);
  }

  Future<void> delete(String id) async {
    final all = await getAll();
    all.removeWhere((k) => k.id == id);
    await saveAll(all);
  }

  Future<bool> hasKeywords() async {
    final prefs = await _prefs;
    return prefs.getString(_key) != null;
  }
}
