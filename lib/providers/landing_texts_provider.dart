import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/landing_texts.dart';
import '../repositories/landing_texts_repository.dart';

final landingTextsRepositoryProvider =
    Provider<LandingTextsRepository>((_) => LandingTextsRepository());

final landingTextsProvider =
    AsyncNotifierProvider<LandingTextsNotifier, LandingTexts>(
        LandingTextsNotifier.new);

class LandingTextsNotifier extends AsyncNotifier<LandingTexts> {
  LandingTextsRepository get _repo =>
      ref.read(landingTextsRepositoryProvider);

  @override
  Future<LandingTexts> build() async {
    return _repo.get();
  }

  Future<void> updateTexts(LandingTexts texts) async {
    await _repo.save(texts);
    state = AsyncData(texts);
  }
}
