import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/landing_image.dart';
import '../models/image_point.dart';
import '../models/book_page.dart';
import '../repositories/landing_repository.dart';

final landingRepositoryProvider = Provider<LandingRepository>((_) => LandingRepository());

final landingProvider =
    AsyncNotifierProvider<LandingNotifier, List<LandingImage>>(LandingNotifier.new);

class LandingNotifier extends AsyncNotifier<List<LandingImage>> {
  static const _uuid = Uuid();

  LandingRepository get _repo => ref.read(landingRepositoryProvider);

  List<LandingImage> get _current => List<LandingImage>.from(state.value ?? []);

  @override
  Future<List<LandingImage>> build() async {
    return _repo.getAll();
  }

  Future<void> addImage(LandingImage image) async {
    await _repo.save(image);
    ref.invalidateSelf();
  }

  Future<void> removeImage(String id) async {
    await _repo.delete(id);
    ref.invalidateSelf();
  }

  Future<void> reorderImages(int oldIndex, int newIndex) async {
    final current = _current;
    if (oldIndex < newIndex) newIndex -= 1;
    final item = current.removeAt(oldIndex);
    current.insert(newIndex, item);
    final updated = <LandingImage>[
      for (int i = 0; i < current.length; i++) current[i].copyWith(order: i),
    ];
    await _repo.saveAll(updated);
    state = AsyncData(updated);
  }

  Future<void> addPoint(String imageId, {
    required double xPercent,
    required double yPercent,
  }) async {
    final images = _current;
    final idx = images.indexWhere((img) => img.id == imageId);
    if (idx == -1) return;

    final newPoint = ImagePoint(
      id: _uuid.v4(),
      xPercent: xPercent,
      yPercent: yPercent,
      tooltipText: '',
    );
    final updated = images[idx].copyWith(
      points: [...images[idx].points, newPoint],
    );
    images[idx] = updated;
    await _repo.save(updated);
    state = AsyncData(images);
  }

  Future<void> updatePoint(String imageId, ImagePoint point) async {
    final images = _current;
    final idx = images.indexWhere((img) => img.id == imageId);
    if (idx == -1) return;

    final points = images[idx].points.map((p) => p.id == point.id ? point : p).toList();
    final updated = images[idx].copyWith(points: points);
    images[idx] = updated;
    await _repo.save(updated);
    state = AsyncData(images);
  }

  Future<void> removePoint(String imageId, String pointId) async {
    final images = _current;
    final idx = images.indexWhere((img) => img.id == imageId);
    if (idx == -1) return;

    final points = images[idx].points.where((p) => p.id != pointId).toList();
    final updated = images[idx].copyWith(points: points);
    images[idx] = updated;
    await _repo.save(updated);
    state = AsyncData(images);
  }

  Future<void> updateBookPage(String imageId, String pointId, BookPage page) async {
    final images = _current;
    final imgIdx = images.indexWhere((img) => img.id == imageId);
    if (imgIdx == -1) return;

    final points = images[imgIdx].points.map((p) {
      if (p.id != pointId) return p;
      final pages = p.pages.map((pg) => pg.id == page.id ? page : pg).toList();
      return p.copyWith(pages: pages);
    }).toList();

    final updated = images[imgIdx].copyWith(points: points);
    images[imgIdx] = updated;
    await _repo.save(updated);
    state = AsyncData(images);
  }

  Future<void> addBookPage(String imageId, String pointId, BookPage page) async {
    final images = _current;
    final imgIdx = images.indexWhere((img) => img.id == imageId);
    if (imgIdx == -1) return;

    final points = images[imgIdx].points.map((p) {
      if (p.id != pointId) return p;
      return p.copyWith(pages: [...p.pages, page]);
    }).toList();

    final updated = images[imgIdx].copyWith(points: points);
    images[imgIdx] = updated;
    await _repo.save(updated);
    state = AsyncData(images);
  }

  Future<void> removeBookPage(String imageId, String pointId, String pageId) async {
    final images = _current;
    final imgIdx = images.indexWhere((img) => img.id == imageId);
    if (imgIdx == -1) return;

    final points = images[imgIdx].points.map((p) {
      if (p.id != pointId) return p;
      final pages = p.pages.where((pg) => pg.id != pageId).toList();
      return p.copyWith(pages: pages);
    }).toList();

    final updated = images[imgIdx].copyWith(points: points);
    images[imgIdx] = updated;
    await _repo.save(updated);
    state = AsyncData(images);
  }

  Future<void> reorderBookPages(
    String imageId,
    String pointId,
    int oldIndex,
    int newIndex,
  ) async {
    final images = _current;
    final imgIdx = images.indexWhere((img) => img.id == imageId);
    if (imgIdx == -1) return;

    final points = images[imgIdx].points.map((p) {
      if (p.id != pointId) return p;
      final pages = [...p.pages]..sort((a, b) => a.order.compareTo(b.order));
      if (oldIndex < newIndex) newIndex -= 1;
      final item = pages.removeAt(oldIndex);
      pages.insert(newIndex, item);
      final reordered = <BookPage>[
        for (int i = 0; i < pages.length; i++) pages[i].copyWith(order: i),
      ];
      return p.copyWith(pages: reordered);
    }).toList();

    final updated = images[imgIdx].copyWith(points: points);
    images[imgIdx] = updated;
    await _repo.save(updated);
    state = AsyncData(images);
  }
}
