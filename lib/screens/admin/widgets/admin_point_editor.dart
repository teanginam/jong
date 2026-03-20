import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_sizes.dart';
import '../../../constants/app_text_styles.dart';
import '../../../models/image_point.dart';
import '../../../models/landing_image.dart';
import '../../../providers/admin_provider.dart';
import '../../../providers/landing_provider.dart';
import '../../../utils/app_dialog.dart';
import '../../../utils/app_image.dart';
import '../../../utils/app_notification.dart';
import 'admin_book_page_editor.dart';

class AdminPointEditor extends ConsumerWidget {
  const AdminPointEditor({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adminState = ref.watch(adminProvider);
    final landingAsync = ref.watch(landingProvider);

    final selectedId = adminState.selectedImageId;
    if (selectedId == null) {
      return Center(
        child: Text('왼쪽에서 이미지를 선택하세요', style: AppTextStyles.bodySecondary),
      );
    }

    return landingAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
      error: (e, _) => Center(child: Text('오류', style: AppTextStyles.body)),
      data: (images) {
        final image = images.where((i) => i.id == selectedId).firstOrNull;
        if (image == null) return const SizedBox.shrink();

        final editingPointId = adminState.editingPointId;
        final editingPoint = editingPointId != null
            ? image.points.where((p) => p.id == editingPointId).firstOrNull
            : null;

        return Row(
          children: [
            // 이미지 + 핀 편집 영역
            Expanded(
              flex: 3,
              child: _ImagePinArea(image: image),
            ),
            // 핀 상세 편집 패널
            if (editingPoint != null) ...[
              const VerticalDivider(color: AppColors.border, width: 1),
              SizedBox(
                width: 300,
                child: _PointDetailPanel(
                  imageId: image.id,
                  point: editingPoint,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ImagePinArea extends ConsumerWidget {
  final LandingImage image;
  const _ImagePinArea({required this.image});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adminState = ref.watch(adminProvider);
    final placementMode = adminState.pointPlacementMode;

    return Column(
      children: [
        // 툴바
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.md,
            vertical: AppSizes.sm,
          ),
          color: AppColors.surfaceVariant,
          child: Row(
            children: [
              Text('핀 편집', style: AppTextStyles.bodySecondary),
              const Spacer(),
              _ToolbarButton(
                label: placementMode ? '배치 모드 ON' : '핀 추가',
                icon: placementMode ? Icons.location_on : Icons.add_location_alt_outlined,
                active: placementMode,
                onTap: () => ref.read(adminProvider.notifier).togglePointPlacementMode(),
              ),
            ],
          ),
        ),
        const Divider(color: AppColors.border, height: 1),
        // 이미지 영역 — 16:9 고정 비율 (랜딩과 동일하여 핀 좌표 일치)
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = Size(constraints.maxWidth, constraints.maxHeight);
                  return MouseRegion(
                    cursor: placementMode
                        ? SystemMouseCursors.precise
                        : SystemMouseCursors.basic,
                    child: GestureDetector(
                      onTapDown: placementMode
                          ? (details) => _placePin(context, ref, details, size)
                          : null,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AppImage(
                            imageUrl: image.imageUrl,
                            imageBase64: image.imageBase64.isNotEmpty
                                ? image.imageBase64
                                : null,
                            fit: BoxFit.cover,
                          ),
                          if (placementMode)
                            Container(color: AppColors.accent.withValues(alpha: 0.08)),
                          // 핀 마커들 (관리자용)
                          ...image.points.map(
                            (point) => _AdminPinMarker(
                              point: point,
                              containerSize: size,
                              imageId: image.id,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _placePin(
    BuildContext context,
    WidgetRef ref,
    TapDownDetails details,
    Size size,
  ) {
    final xPercent = (details.localPosition.dx / size.width).clamp(0.0, 1.0);
    final yPercent = (details.localPosition.dy / size.height).clamp(0.0, 1.0);

    ref.read(landingProvider.notifier).addPoint(
      image.id,
      xPercent: xPercent,
      yPercent: yPercent,
    );
    ref.read(adminProvider.notifier).setPointPlacementMode(false);

    AppNotification.show(context, '핀이 추가되었습니다.', type: NotificationType.success);
  }
}

class _AdminPinMarker extends ConsumerWidget {
  final ImagePoint point;
  final Size containerSize;
  final String imageId;

  const _AdminPinMarker({
    required this.point,
    required this.containerSize,
    required this.imageId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adminState = ref.watch(adminProvider);
    final selected = adminState.editingPointId == point.id;

    final left = containerSize.width * point.xPercent - AppSizes.pointSize / 2;
    final top = containerSize.height * point.yPercent - AppSizes.pointSize / 2;

    return Positioned(
      left: left,
      top: top,
      child: GestureDetector(
        onTap: () => ref.read(adminProvider.notifier).selectPoint(
          selected ? null : point.id,
        ),
        child: Container(
          width: AppSizes.pointSize + 4,
          height: AppSizes.pointSize + 4,
          decoration: BoxDecoration(
            color: selected ? AppColors.accent : AppColors.pointFill,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? AppColors.background : AppColors.pointBorder,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: (selected ? AppColors.accent : AppColors.pointFill)
                    .withValues(alpha: 0.5),
                blurRadius: 8,
              ),
            ],
          ),
          child: selected
              ? const Icon(Icons.edit, size: 10, color: AppColors.background)
              : null,
        ),
      ),
    );
  }
}

class _PointDetailPanel extends ConsumerStatefulWidget {
  final String imageId;
  final ImagePoint point;

  const _PointDetailPanel({required this.imageId, required this.point});

  @override
  ConsumerState<_PointDetailPanel> createState() => _PointDetailPanelState();
}

class _PointDetailPanelState extends ConsumerState<_PointDetailPanel> {
  late TextEditingController _tooltipCtrl;

  @override
  void initState() {
    super.initState();
    _tooltipCtrl = TextEditingController(text: widget.point.tooltipText);
  }

  @override
  void didUpdateWidget(_PointDetailPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.point.id != widget.point.id) {
      _tooltipCtrl.text = widget.point.tooltipText;
    }
  }

  @override
  void dispose() {
    _tooltipCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 패널 헤더
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.md,
            vertical: AppSizes.sm,
          ),
          color: AppColors.surfaceVariant,
          child: Row(
            children: [
              Text('핀 설정', style: AppTextStyles.bodySecondary),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                onPressed: _deletePoint,
                splashRadius: 16,
              ),
            ],
          ),
        ),
        const Divider(color: AppColors.border, height: 1),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('호버 툴팁 텍스트', style: AppTextStyles.caption),
                const SizedBox(height: AppSizes.xs),
                TextField(
                  controller: _tooltipCtrl,
                  style: AppTextStyles.bodySecondary,
                  maxLines: 3,
                  decoration: _inputDecoration('핀에 마우스를 올릴 때 표시됩니다'),
                  onChanged: (_) => _saveTooltip(),
                ),
                const SizedBox(height: AppSizes.lg),
                const Divider(color: AppColors.border),
                const SizedBox(height: AppSizes.md),
                Text('책 페이지', style: AppTextStyles.caption),
                const SizedBox(height: AppSizes.sm),
                AdminBookPageEditor(
                  imageId: widget.imageId,
                  point: widget.point,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _saveTooltip() async {
    final updated = widget.point.copyWith(tooltipText: _tooltipCtrl.text);
    await ref.read(landingProvider.notifier).updatePoint(widget.imageId, updated);
  }

  Future<void> _deletePoint() async {
    final ok = await AppDialog.showConfirm(
      context,
      message: '이 핀을 삭제하시겠습니까?',
      confirmLabel: '삭제',
    );
    if (!ok || !mounted) return;
    await ref.read(landingProvider.notifier).removePoint(widget.imageId, widget.point.id);
    if (!mounted) return;
    ref.read(adminProvider.notifier).selectPoint(null);
    AppNotification.show(context, '핀이 삭제되었습니다.', type: NotificationType.success);
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.caption,
        filled: true,
        fillColor: AppColors.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          borderSide: const BorderSide(color: AppColors.accent),
        ),
        contentPadding: const EdgeInsets.all(AppSizes.sm),
      );
}

class _ToolbarButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _ToolbarButton({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md,
          vertical: AppSizes.xs + 2,
        ),
        decoration: BoxDecoration(
          color: active ? AppColors.accent : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: Border.all(color: active ? AppColors.accent : AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14,
                color: active ? AppColors.background : AppColors.textSecondary),
            const SizedBox(width: AppSizes.xs),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: active ? AppColors.background : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
