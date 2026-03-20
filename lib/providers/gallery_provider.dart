import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/post.dart';
import '../repositories/gallery_repository.dart';

final galleryRepositoryProvider = Provider<GalleryRepository>((_) => GalleryRepository());

final galleryProvider =
    AsyncNotifierProvider<GalleryNotifier, List<Post>>(GalleryNotifier.new);

class GalleryNotifier extends AsyncNotifier<List<Post>> {
  GalleryRepository get _repo => ref.read(galleryRepositoryProvider);

  List<Post> get _current => List<Post>.from(state.value ?? []);

  @override
  Future<List<Post>> build() async {
    return _repo.getAll();
  }

  Future<void> addPost(Post post) async {
    await _repo.save(post);
    ref.invalidateSelf();
  }

  Future<void> updatePost(Post post) async {
    await _repo.save(post);
    final current = _current;
    final idx = current.indexWhere((p) => p.id == post.id);
    if (idx != -1) {
      current[idx] = post;
      state = AsyncData(current);
    }
  }

  Future<void> removePost(String id) async {
    await _repo.delete(id);
    ref.invalidateSelf();
  }

  Future<void> reorderPosts(int oldIndex, int newIndex) async {
    final current = _current;
    if (oldIndex < newIndex) newIndex -= 1;
    final item = current.removeAt(oldIndex);
    current.insert(newIndex, item);
    final updated = <Post>[
      for (int i = 0; i < current.length; i++) current[i].copyWith(order: i),
    ];
    await _repo.saveAll(updated);
    state = AsyncData(updated);
  }
}
