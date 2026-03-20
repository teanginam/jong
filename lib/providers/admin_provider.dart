import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminState {
  final String? selectedImageId;
  final bool pointPlacementMode;
  final String? editingPointId;
  final int selectedTab; // 0=랜딩, 1=게시글, 2=키워드, 3=텍스트
  final String? selectedKeywordId;
  final String? editingPolaroidId;

  const AdminState({
    this.selectedImageId,
    this.pointPlacementMode = false,
    this.editingPointId,
    this.selectedTab = 0,
    this.selectedKeywordId,
    this.editingPolaroidId,
  });

  AdminState copyWith({
    String? selectedImageId,
    bool? pointPlacementMode,
    String? editingPointId,
    int? selectedTab,
    String? selectedKeywordId,
    String? editingPolaroidId,
    bool clearSelectedImage = false,
    bool clearEditingPoint = false,
    bool clearSelectedKeyword = false,
    bool clearEditingPolaroid = false,
  }) {
    return AdminState(
      selectedImageId: clearSelectedImage ? null : selectedImageId ?? this.selectedImageId,
      pointPlacementMode: pointPlacementMode ?? this.pointPlacementMode,
      editingPointId: clearEditingPoint ? null : editingPointId ?? this.editingPointId,
      selectedTab: selectedTab ?? this.selectedTab,
      selectedKeywordId:
          clearSelectedKeyword ? null : selectedKeywordId ?? this.selectedKeywordId,
      editingPolaroidId:
          clearEditingPolaroid ? null : editingPolaroidId ?? this.editingPolaroidId,
    );
  }
}

final adminProvider = NotifierProvider<AdminNotifier, AdminState>(AdminNotifier.new);

class AdminNotifier extends Notifier<AdminState> {
  @override
  AdminState build() => const AdminState();

  void selectImage(String? id) {
    state = state.copyWith(
      selectedImageId: id,
      clearSelectedImage: id == null,
      clearEditingPoint: true,
      pointPlacementMode: false,
    );
  }

  void togglePointPlacementMode() {
    state = state.copyWith(pointPlacementMode: !state.pointPlacementMode);
  }

  void setPointPlacementMode(bool value) {
    state = state.copyWith(pointPlacementMode: value);
  }

  void selectPoint(String? id) {
    state = state.copyWith(
      editingPointId: id,
      clearEditingPoint: id == null,
      pointPlacementMode: false,
    );
  }

  void selectKeyword(String? id) {
    state = state.copyWith(
      selectedKeywordId: id,
      clearSelectedKeyword: id == null,
      clearEditingPolaroid: true,
    );
  }

  void selectPolaroid(String? id) {
    state = state.copyWith(
      editingPolaroidId: id,
      clearEditingPolaroid: id == null,
    );
  }

  void setTab(int tab) {
    state = state.copyWith(
      selectedTab: tab,
      clearSelectedImage: true,
      clearEditingPoint: true,
      clearSelectedKeyword: true,
      clearEditingPolaroid: true,
      pointPlacementMode: false,
    );
  }
}
