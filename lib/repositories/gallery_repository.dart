import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/post.dart';

class GalleryRepository {
  static const _key = 'posts';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<List<Post>> getAll() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    final posts = list
        .map((e) => Post.fromJson(e as Map<String, dynamic>))
        .toList();
    posts.sort((a, b) => a.order.compareTo(b.order));
    return posts;
  }

  Future<void> saveAll(List<Post> posts) async {
    final prefs = await _prefs;
    final json = jsonEncode(posts.map((p) => p.toJson()).toList());
    await prefs.setString(_key, json);
  }

  Future<void> save(Post post) async {
    final all = await getAll();
    final idx = all.indexWhere((p) => p.id == post.id);
    if (idx == -1) {
      all.add(post);
    } else {
      all[idx] = post;
    }
    await saveAll(all);
  }

  Future<void> delete(String id) async {
    final all = await getAll();
    all.removeWhere((p) => p.id == id);
    await saveAll(all);
  }
}
