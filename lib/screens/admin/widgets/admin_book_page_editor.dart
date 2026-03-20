import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_sizes.dart';
import '../../../constants/app_text_styles.dart';
import '../../../models/book_page.dart';
import '../../../models/image_point.dart';
import '../../../providers/landing_provider.dart';
import '../../../utils/app_dialog.dart';
import '../../../utils/app_image.dart';
import '../../../utils/app_notification.dart';
import '../../../utils/image_picker_util.dart';

class AdminBookPageEditor extends ConsumerWidget {
  final String imageId;
  final ImagePoint point;

  const AdminBookPageEditor({
    super.key,
    required this.imageId,
    required this.point,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pages = [...point.pages]..sort((a, b) => a.order.compareTo(b.order));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (pages.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
            child: Text('페이지가 없습니다', style: AppTextStyles.caption),
          )
        else
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: pages.length,
            onReorder: (oldIndex, newIndex) {
              ref.read(landingProvider.notifier).reorderBookPages(
                imageId,
                point.id,
                oldIndex,
                newIndex,
              );
            },
            itemBuilder: (_, i) => _BookPageTile(
              key: ValueKey(pages[i].id),
              page: pages[i],
              imageId: imageId,
              pointId: point.id,
            ),
          ),
        const SizedBox(height: AppSizes.sm),
        GestureDetector(
          onTap: () => _addPage(context, ref),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border, style: BorderStyle.solid),
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add, size: 14, color: AppColors.textTertiary),
                const SizedBox(width: AppSizes.xs),
                Text('페이지 추가', style: AppTextStyles.caption),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _addPage(BuildContext context, WidgetRef ref) async {
    final newPage = BookPage(
      id: const Uuid().v4(),
      text: '',
      order: point.pages.length,
    );
    await ref.read(landingProvider.notifier).addBookPage(imageId, point.id, newPage);
    if (context.mounted) {
      AppNotification.show(context, '페이지가 추가되었습니다.', type: NotificationType.success);
    }
  }
}

class _BookPageTile extends ConsumerStatefulWidget {
  final BookPage page;
  final String imageId;
  final String pointId;

  const _BookPageTile({
    super.key,
    required this.page,
    required this.imageId,
    required this.pointId,
  });

  @override
  ConsumerState<_BookPageTile> createState() => _BookPageTileState();
}

class _BookPageTileState extends ConsumerState<_BookPageTile> {
  late TextEditingController _textCtrl;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _textCtrl = TextEditingController(text: widget.page.text);
  }

  @override
  void didUpdateWidget(_BookPageTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page.id != widget.page.id) {
      _textCtrl.text = widget.page.text;
    }
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final updated = widget.page.copyWith(text: _textCtrl.text);
    await ref.read(landingProvider.notifier).updateBookPage(
      widget.imageId,
      widget.pointId,
      updated,
    );
  }

  Future<void> _pickImage() async {
    final base64 = await ImagePickerUtil.pickImageAsBase64();
    if (base64 == null) return;
    final updated = widget.page.copyWith(imageBase64: base64);
    await ref.read(landingProvider.notifier).updateBookPage(
      widget.imageId,
      widget.pointId,
      updated,
    );
    if (mounted) {
      AppNotification.show(context, '이미지가 설정되었습니다.', type: NotificationType.success);
    }
  }

  Future<void> _delete() async {
    final ok = await AppDialog.showConfirm(
      context,
      message: '이 페이지를 삭제하시겠습니까?',
      confirmLabel: '삭제',
    );
    if (ok && mounted) {
      await ref.read(landingProvider.notifier).removeBookPage(
        widget.imageId,
        widget.pointId,
        widget.page.id,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.xs),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          // 타이틀 행
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.sm,
                vertical: AppSizes.xs + 2,
              ),
              child: Row(
                children: [
                  const Icon(Icons.drag_handle, size: 16, color: AppColors.textTertiary),
                  const SizedBox(width: AppSizes.xs),
                  Text('페이지 ${widget.page.order + 1}', style: AppTextStyles.caption),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 14, color: AppColors.error),
                    onPressed: _delete,
                    splashRadius: 12,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: AppSizes.xs),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    size: 16,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
            ),
          ),
          // 편집 영역
          if (_expanded) ...[
            const Divider(color: AppColors.border, height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSizes.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 이미지 미리보기 + 선택 버튼
                  if ((widget.page.imageUrl != null && widget.page.imageUrl!.isNotEmpty) ||
                      (widget.page.imageBase64 != null && widget.page.imageBase64!.isNotEmpty))
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                          child: AppImage(
                            imageUrl: widget.page.imageUrl,
                            imageBase64: widget.page.imageBase64,
                            height: 100,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(Icons.edit, size: 12, color: AppColors.textSecondary),
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        width: double.infinity,
                        height: 60,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.image_outlined, size: 14, color: AppColors.textTertiary),
                            const SizedBox(width: AppSizes.xs),
                            Text('이미지 선택', style: AppTextStyles.caption),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSizes.sm),
                  TextField(
                    controller: _textCtrl,
                    style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary),
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: '페이지 내용을 입력하세요',
                      hintStyle: AppTextStyles.caption,
                      filled: true,
                      fillColor: AppColors.surface,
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
                    ),
                    onChanged: (_) => _save(),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
