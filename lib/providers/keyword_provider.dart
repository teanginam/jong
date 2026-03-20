import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/keyword.dart';
import '../models/polaroid.dart';
import '../repositories/keyword_repository.dart';

final keywordRepositoryProvider =
    Provider<KeywordRepository>((_) => KeywordRepository());

final keywordProvider =
    AsyncNotifierProvider<KeywordNotifier, List<Keyword>>(KeywordNotifier.new);

class KeywordNotifier extends AsyncNotifier<List<Keyword>> {
  static const _uuid = Uuid();

  KeywordRepository get _repo => ref.read(keywordRepositoryProvider);

  List<Keyword> get _current => List<Keyword>.from(state.value ?? []);

  @override
  Future<List<Keyword>> build() async {
    return _repo.getAll();
  }

  Future<void> addKeyword(Keyword keyword) async {
    await _repo.save(keyword);
    ref.invalidateSelf();
  }

  Future<void> updateKeyword(Keyword keyword) async {
    final keywords = _current;
    final idx = keywords.indexWhere((k) => k.id == keyword.id);
    if (idx == -1) return;
    keywords[idx] = keyword;
    await _repo.save(keyword);
    state = AsyncData(keywords);
  }

  Future<void> removeKeyword(String id) async {
    await _repo.delete(id);
    final keywords = _current..removeWhere((k) => k.id == id);
    state = AsyncData(keywords);
  }

  Future<void> reorderKeywords(int oldIndex, int newIndex) async {
    final current = _current;
    if (oldIndex < newIndex) newIndex -= 1;
    final item = current.removeAt(oldIndex);
    current.insert(newIndex, item);
    await _repo.saveAll(current);
    state = AsyncData(current);
  }

  Future<void> addPolaroid(String keywordId, Polaroid polaroid) async {
    final keywords = _current;
    final idx = keywords.indexWhere((k) => k.id == keywordId);
    if (idx == -1) return;
    final updated = keywords[idx].copyWith(
      polaroids: [...keywords[idx].polaroids, polaroid],
    );
    keywords[idx] = updated;
    await _repo.save(updated);
    state = AsyncData(keywords);
  }

  Future<void> updatePolaroid(String keywordId, Polaroid polaroid) async {
    final keywords = _current;
    final idx = keywords.indexWhere((k) => k.id == keywordId);
    if (idx == -1) return;
    final polaroids = keywords[idx]
        .polaroids
        .map((p) => p.id == polaroid.id ? polaroid : p)
        .toList();
    final updated = keywords[idx].copyWith(polaroids: polaroids);
    keywords[idx] = updated;
    await _repo.save(updated);
    state = AsyncData(keywords);
  }

  Future<void> removePolaroid(String keywordId, String polaroidId) async {
    final keywords = _current;
    final idx = keywords.indexWhere((k) => k.id == keywordId);
    if (idx == -1) return;
    final polaroids =
        keywords[idx].polaroids.where((p) => p.id != polaroidId).toList();
    final updated = keywords[idx].copyWith(polaroids: polaroids);
    keywords[idx] = updated;
    await _repo.save(updated);
    state = AsyncData(keywords);
  }

  Future<void> reorderPolaroids(
    String keywordId,
    int oldIndex,
    int newIndex,
  ) async {
    final keywords = _current;
    final idx = keywords.indexWhere((k) => k.id == keywordId);
    if (idx == -1) return;
    final polaroids = [...keywords[idx].polaroids]
      ..sort((a, b) => a.order.compareTo(b.order));
    if (oldIndex < newIndex) newIndex -= 1;
    final item = polaroids.removeAt(oldIndex);
    polaroids.insert(newIndex, item);
    final reordered = <Polaroid>[
      for (int i = 0; i < polaroids.length; i++) polaroids[i].copyWith(order: i),
    ];
    final updated = keywords[idx].copyWith(polaroids: reordered);
    keywords[idx] = updated;
    await _repo.save(updated);
    state = AsyncData(keywords);
  }

  String generateId() => _uuid.v4();
}
