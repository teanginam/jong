import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_sizes.dart';
import '../../../constants/app_text_styles.dart';
import '../../../models/landing_image.dart';
import '../../../providers/admin_provider.dart';
import '../../../providers/landing_provider.dart';
import '../../../utils/app_dialog.dart';
import '../../../utils/app_notification.dart';
import '../../../utils/image_picker_util.dart';

class AdminImageList extends ConsumerWidget {
  const AdminImageList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final landingAsync = ref.watch(landingProvider);
    final adminState = ref.watch(adminProvider);

    return landingAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
      error: (e, _) => Center(child: Text('오류', style: AppTextStyles.body)),
      data: (images) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSizes.md),
            child: Row(
              children: [
                Text('랜딩 이미지', style: AppTextStyles.title),
                const Spacer(),
                _AddImageButton(),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          if (images.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSizes.xl),
              child: Text('이미지를 추가해주세요', style: AppTextStyles.bodySecondary),
            )
          else
            Expanded(
              child: ReorderableListView.builder(
                padding: EdgeInsets.zero,
                itemCount: images.length,
                onReorder: (oldIndex, newIndex) {
                  ref.read(landingProvider.notifier).reorderImages(oldIndex, newIndex);
                },
                itemBuilder: (_, i) {
                  final img = images[i];
                  final selected = adminState.selectedImageId == img.id;
                  return _ImageTile(
                    key: ValueKey(img.id),
                    image: img,
                    selected: selected,
                    onTap: () => ref.read(adminProvider.notifier).selectImage(
                      selected ? null : img.id,
                    ),
                    onDelete: () async {
                      final ok = await AppDialog.showConfirm(
                        context,
                        message: '이 이미지를 삭제하시겠습니까?\n해당 이미지의 핀도 모두 삭제됩니다.',
                        confirmLabel: '삭제',
                      );
                      if (ok) {
                        await ref.read(landingProvider.notifier).removeImage(img.id);
                        if (adminState.selectedImageId == img.id) {
                          ref.read(adminProvider.notifier).selectImage(null);
                        }
                        if (context.mounted) {
                          AppNotification.show(context, '이미지가 삭제되었습니다.',
                              type: NotificationType.success);
                        }
                      }
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _ImageTile extends StatelessWidget {
  final LandingImage image;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _ImageTile({
    super.key,
    required this.image,
    required this.selected,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.symmetric(horizontal: AppSizes.sm, vertical: AppSizes.xs),
        padding: const EdgeInsets.all(AppSizes.sm),
        decoration: BoxDecoration(
          color: selected ? AppColors.surfaceVariant : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: Border.all(
            color: selected ? AppColors.accent : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              child: Image.memory(
                base64Decode(image.imageBase64),
                width: 56,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 56,
                  height: 40,
                  color: AppColors.surfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('이미지 ${image.order + 1}', style: AppTextStyles.bodySecondary),
                  Text('핀 ${image.points.length}개', style: AppTextStyles.caption),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.textTertiary),
              onPressed: onDelete,
              splashRadius: 16,
            ),
            const Icon(Icons.drag_handle, color: AppColors.textTertiary, size: 18),
          ],
        ),
      ),
    );
  }
}

class _AddImageButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => _pickAndAdd(context, ref),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md,
          vertical: AppSizes.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add, size: 16, color: AppColors.background),
            const SizedBox(width: AppSizes.xs),
            Text(
              '이미지 추가',
              style: AppTextStyles.caption.copyWith(color: AppColors.background),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndAdd(BuildContext context, WidgetRef ref) async {
    try {
      final images = ref.read(landingProvider).value ?? [];
      final base64 = await ImagePickerUtil.pickImageAsBase64();
      if (base64 == null) return;

      final image = LandingImage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        imageBase64: base64,
        order: images.length,
      );
      await ref.read(landingProvider.notifier).addImage(image);
      if (context.mounted) {
        AppNotification.show(context, '이미지가 추가되었습니다.', type: NotificationType.success);
      }
    } catch (e) {
      if (context.mounted) {
        AppNotification.show(context, '이미지 추가에 실패했습니다.', type: NotificationType.error);
      }
    }
  }

}
