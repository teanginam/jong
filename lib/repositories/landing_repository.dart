import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/landing_image.dart';

class LandingRepository {
  static const _key = 'landing_images';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<List<LandingImage>> getAll() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    final images = list
        .map((e) => LandingImage.fromJson(e as Map<String, dynamic>))
        .toList();
    images.sort((a, b) => a.order.compareTo(b.order));
    return images;
  }

  Future<void> saveAll(List<LandingImage> images) async {
    final prefs = await _prefs;
    final json = jsonEncode(images.map((i) => i.toJson()).toList());
    await prefs.setString(_key, json);
  }

  Future<void> save(LandingImage image) async {
    final all = await getAll();
    final idx = all.indexWhere((i) => i.id == image.id);
    if (idx == -1) {
      all.add(image);
    } else {
      all[idx] = image;
    }
    await saveAll(all);
  }

  Future<void> delete(String id) async {
    final all = await getAll();
    all.removeWhere((i) => i.id == id);
    await saveAll(all);
  }
}
