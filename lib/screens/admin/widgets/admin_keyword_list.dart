import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_sizes.dart';
import '../../../constants/app_text_styles.dart';
import '../../../models/keyword.dart';
import '../../../providers/admin_provider.dart';
import '../../../providers/keyword_provider.dart';
import '../../../utils/app_dialog.dart';
import '../../../utils/app_notification.dart';

class AdminKeywordList extends ConsumerWidget {
  const AdminKeywordList({super.key});

  static const _uuid = Uuid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keywordsAsync = ref.watch(keywordProvider);
    final adminState = ref.watch(adminProvider);

    return keywordsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
      error: (e, _) => Center(child: Text('오류', style: AppTextStyles.body)),
      data: (keywords) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSizes.md),
            child: Row(
              children: [
                Text('키워드', style: AppTextStyles.title),
                const Spacer(),
                _AddButton(onTap: () => _addKeyword(context, ref, keywords.length)),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          if (keywords.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSizes.xl),
              child: Text('키워드를 추가해주세요', style: AppTextStyles.bodySecondary),
            )
          else
            Expanded(
              child: ReorderableListView.builder(
                padding: EdgeInsets.zero,
                itemCount: keywords.length,
                onReorder: (oldIndex, newIndex) {
                  ref.read(keywordProvider.notifier).reorderKeywords(oldIndex, newIndex);
                },
                itemBuilder: (_, i) {
                  final kw = keywords[i];
                  final selected = adminState.selectedKeywordId == kw.id;
                  return _KeywordTile(
                    key: ValueKey(kw.id),
                    keyword: kw,
                    selected: selected,
                    onTap: () => ref.read(adminProvider.notifier).selectKeyword(
                          selected ? null : kw.id,
                        ),
                    onDelete: () async {
                      final ok = await AppDialog.showConfirm(
                        context,
                        message: '"${kw.text}" 키워드를 삭제하시겠습니까?',
                        confirmLabel: '삭제',
                      );
                      if (ok) {
                        await ref.read(keywordProvider.notifier).removeKeyword(kw.id);
                        if (adminState.selectedKeywordId == kw.id) {
                          ref.read(adminProvider.notifier).selectKeyword(null);
                        }
                        if (context.mounted) {
                          AppNotification.show(context, '키워드가 삭제되었습니다.',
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

  Future<void> _addKeyword(BuildContext context, WidgetRef ref, int count) async {
    final newKeyword = Keyword(
      id: _uuid.v4(),
      text: '새 키워드',
      isFleeing: false,
      fontSize: 28,
      xPercent: 0.5,
      yPercent: 0.5,
    );
    await ref.read(keywordProvider.notifier).addKeyword(newKeyword);
    ref.read(adminProvider.notifier).selectKeyword(newKeyword.id);
    if (context.mounted) {
      AppNotification.show(context, '키워드가 추가되었습니다.', type: NotificationType.success);
    }
  }
}

class _KeywordTile extends StatelessWidget {
  final Keyword keyword;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _KeywordTile({
    super.key,
    required this.keyword,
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
            // 타입 배지
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: keyword.isFleeing
                    ? const Color(0xFFE8824A)
                    : AppColors.accent,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  keyword.isFleeing ? 'F' : 'S',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.background,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSizes.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(keyword.text, style: AppTextStyles.bodySecondary),
                  Text(
                    '${keyword.fontSize.toInt()}pt'
                    '${keyword.isFleeing ? ' (max ${keyword.maxFontSize.toInt()}pt)' : ''}',
                    style: AppTextStyles.caption,
                  ),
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

class _AddButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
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
              '추가',
              style: AppTextStyles.caption.copyWith(color: AppColors.background),
            ),
          ],
        ),
      ),
    );
  }
}
