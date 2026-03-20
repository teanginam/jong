import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_sizes.dart';
import '../../../constants/app_text_styles.dart';
import '../../../models/keyword.dart';
import '../../../models/polaroid.dart';
import '../../../providers/admin_provider.dart';
import '../../../providers/keyword_provider.dart';
import '../../../utils/app_dialog.dart';
import '../../../utils/app_image.dart';
import '../../../utils/app_notification.dart';
import '../../../utils/image_picker_util.dart';

class AdminKeywordEditor extends ConsumerWidget {
  const AdminKeywordEditor({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adminState = ref.watch(adminProvider);
    final keywordsAsync = ref.watch(keywordProvider);
    final selectedId = adminState.selectedKeywordId;

    if (selectedId == null) {
      return Center(
        child: Text('왼쪽에서 키워드를 선택하세요', style: AppTextStyles.bodySecondary),
      );
    }

    return keywordsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
      error: (e, _) => Center(child: Text('오류', style: AppTextStyles.body)),
      data: (keywords) {
        final keyword = keywords.where((k) => k.id == selectedId).firstOrNull;
        if (keyword == null) return const SizedBox.shrink();
        return _KeywordDetailPanel(keyword: keyword);
      },
    );
  }
}

class _KeywordDetailPanel extends ConsumerStatefulWidget {
  final Keyword keyword;
  const _KeywordDetailPanel({required this.keyword});

  @override
  ConsumerState<_KeywordDetailPanel> createState() => _KeywordDetailPanelState();
}

class _KeywordDetailPanelState extends ConsumerState<_KeywordDetailPanel> {
  late TextEditingController _textCtrl;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _textCtrl = TextEditingController(text: widget.keyword.text);
  }

  @override
  void didUpdateWidget(_KeywordDetailPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.keyword.id != widget.keyword.id) {
      _textCtrl.text = widget.keyword.text;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _textCtrl.dispose();
    super.dispose();
  }

  void _onTextChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _update(widget.keyword.copyWith(text: v));
    });
  }

  Future<void> _update(Keyword keyword) async {
    await ref.read(keywordProvider.notifier).updateKeyword(keyword);
  }

  @override
  Widget build(BuildContext context) {
    final kw = widget.keyword;
    return Column(
      children: [
        // 헤더
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.md,
            vertical: AppSizes.sm,
          ),
          color: AppColors.surfaceVariant,
          child: Row(
            children: [
              Text('키워드 설정', style: AppTextStyles.bodySecondary),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                onPressed: _deleteKeyword,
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
                // 텍스트
                Text('키워드 텍스트', style: AppTextStyles.caption),
                const SizedBox(height: AppSizes.xs),
                TextField(
                  controller: _textCtrl,
                  style: AppTextStyles.bodySecondary,
                  onChanged: _onTextChanged,
                  decoration: _inputDecoration('키워드 입력'),
                ),
                const SizedBox(height: AppSizes.lg),

                // 타입 토글
                Text('유형', style: AppTextStyles.caption),
                const SizedBox(height: AppSizes.xs),
                Row(
                  children: [
                    _TypeToggle(
                      label: '고정 (클릭 가능)',
                      active: !kw.isFleeing,
                      onTap: () => _update(kw.copyWith(isFleeing: false)),
                    ),
                    const SizedBox(width: AppSizes.sm),
                    _TypeToggle(
                      label: '도망 (마우스 피함)',
                      active: kw.isFleeing,
                      onTap: () => _update(kw.copyWith(isFleeing: true)),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.lg),

                // 위치
                Text('위치 X (${(kw.xPercent * 100).toInt()}%)', style: AppTextStyles.caption),
                Slider(
                  value: kw.xPercent,
                  min: 0.02,
                  max: 0.92,
                  activeColor: AppColors.accent,
                  inactiveColor: AppColors.border,
                  onChanged: (v) => _update(kw.copyWith(xPercent: v)),
                ),
                Text('위치 Y (${(kw.yPercent * 100).toInt()}%)', style: AppTextStyles.caption),
                Slider(
                  value: kw.yPercent,
                  min: 0.02,
                  max: 0.92,
                  activeColor: AppColors.accent,
                  inactiveColor: AppColors.border,
                  onChanged: (v) => _update(kw.copyWith(yPercent: v)),
                ),
                const SizedBox(height: AppSizes.md),

                // 폰트 크기
                if (kw.isFleeing) ...[
                  Text('기본 크기 (${kw.fontSize.toInt()}pt)', style: AppTextStyles.caption),
                  Slider(
                    value: kw.fontSize,
                    min: 10,
                    max: 40,
                    activeColor: AppColors.accent,
                    inactiveColor: AppColors.border,
                    onChanged: (v) => _update(kw.copyWith(fontSize: v)),
                  ),
                  Text('최대 크기 (${kw.maxFontSize.toInt()}pt)', style: AppTextStyles.caption),
                  Slider(
                    value: kw.maxFontSize,
                    min: 20,
                    max: 80,
                    activeColor: AppColors.accent,
                    inactiveColor: AppColors.border,
                    onChanged: (v) => _update(kw.copyWith(maxFontSize: v)),
                  ),
                ] else ...[
                  Text('폰트 크기 (${kw.fontSize.toInt()}pt)', style: AppTextStyles.caption),
                  Slider(
                    value: kw.fontSize,
                    min: 16,
                    max: 72,
                    activeColor: AppColors.accent,
                    inactiveColor: AppColors.border,
                    onChanged: (v) => _update(kw.copyWith(fontSize: v)),
                  ),
                ],

                // 폴라로이드 (고정 키워드만)
                if (!kw.isFleeing) ...[
                  const SizedBox(height: AppSizes.lg),
                  const Divider(color: AppColors.border),
                  const SizedBox(height: AppSizes.md),
                  Row(
                    children: [
                      Text('폴라로이드', style: AppTextStyles.caption),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => _addPolaroid(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.sm,
                            vertical: AppSizes.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.add, size: 12, color: AppColors.background),
                              const SizedBox(width: AppSizes.xs),
                              Text(
                                '추가',
                                style: AppTextStyles.caption
                                    .copyWith(color: AppColors.background),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.sm),
                  if (kw.polaroids.isEmpty)
                    Text('폴라로이드가 없습니다', style: AppTextStyles.caption),
                  ...(() {
                    final sorted = [...kw.polaroids]
                      ..sort((a, b) => a.order.compareTo(b.order));
                    return sorted
                        .map((p) => _PolaroidItem(
                              key: ValueKey(p.id),
                              polaroid: p,
                              keywordId: kw.id,
                            ))
                        .toList();
                  })(),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _addPolaroid(BuildContext context) async {
    const uuid = Uuid();
    final newPolaroid = Polaroid(
      id: uuid.v4(),
      memo: '',
      rotation: Random().nextDouble() * 16.0 - 8.0,
      order: widget.keyword.polaroids.length,
    );
    await ref.read(keywordProvider.notifier).addPolaroid(widget.keyword.id, newPolaroid);
    if (context.mounted) {
      AppNotification.show(context, '폴라로이드가 추가되었습니다.', type: NotificationType.success);
    }
  }

  Future<void> _deleteKeyword() async {
    final ok = await AppDialog.showConfirm(
      context,
      message: '"${widget.keyword.text}" 키워드를 삭제하시겠습니까?',
      confirmLabel: '삭제',
    );
    if (!ok || !mounted) return;
    await ref.read(keywordProvider.notifier).removeKeyword(widget.keyword.id);
    ref.read(adminProvider.notifier).selectKeyword(null);
    if (mounted) {
      AppNotification.show(context, '키워드가 삭제되었습니다.', type: NotificationType.success);
    }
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

class _PolaroidItem extends ConsumerStatefulWidget {
  final Polaroid polaroid;
  final String keywordId;

  const _PolaroidItem({
    super.key,
    required this.polaroid,
    required this.keywordId,
  });

  @override
  ConsumerState<_PolaroidItem> createState() => _PolaroidItemState();
}

class _PolaroidItemState extends ConsumerState<_PolaroidItem> {
  late TextEditingController _memoCtrl;
  bool _expanded = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _memoCtrl = TextEditingController(text: widget.polaroid.memo);
  }

  @override
  void didUpdateWidget(_PolaroidItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.polaroid.id != widget.polaroid.id) {
      _memoCtrl.text = widget.polaroid.memo;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _memoCtrl.dispose();
    super.dispose();
  }

  void _onMemoChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      ref.read(keywordProvider.notifier).updatePolaroid(
            widget.keywordId,
            widget.polaroid.copyWith(memo: v),
          );
    });
  }

  Future<void> _pickImage() async {
    final base64 = await ImagePickerUtil.pickImageAsBase64();
    if (base64 == null) return;
    await ref.read(keywordProvider.notifier).updatePolaroid(
          widget.keywordId,
          widget.polaroid.copyWith(imageBase64: base64),
        );
    if (mounted) {
      AppNotification.show(context, '이미지가 설정되었습니다.', type: NotificationType.success);
    }
  }

  Future<void> _delete() async {
    final ok = await AppDialog.showConfirm(
      context,
      message: '이 폴라로이드를 삭제하시겠습니까?',
      confirmLabel: '삭제',
    );
    if (ok && mounted) {
      await ref.read(keywordProvider.notifier).removePolaroid(
            widget.keywordId,
            widget.polaroid.id,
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
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.sm,
                vertical: AppSizes.xs + 2,
              ),
              child: Row(
                children: [
                  const Icon(Icons.photo_outlined, size: 14, color: AppColors.textTertiary),
                  const SizedBox(width: AppSizes.xs),
                  Expanded(
                    child: Text(
                      widget.polaroid.memo.isEmpty ? '메모 없음' : widget.polaroid.memo,
                      style: AppTextStyles.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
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
          if (_expanded) ...[
            const Divider(color: AppColors.border, height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSizes.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 이미지
                  if ((widget.polaroid.imageUrl != null &&
                          widget.polaroid.imageUrl!.isNotEmpty) ||
                      (widget.polaroid.imageBase64 != null &&
                          widget.polaroid.imageBase64!.isNotEmpty))
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                          child: AppImage(
                            imageUrl: widget.polaroid.imageUrl,
                            imageBase64: widget.polaroid.imageBase64,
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
                              child: const Icon(Icons.edit,
                                  size: 12, color: AppColors.textSecondary),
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
                            const Icon(Icons.image_outlined,
                                size: 14, color: AppColors.textTertiary),
                            const SizedBox(width: AppSizes.xs),
                            Text('이미지 선택', style: AppTextStyles.caption),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSizes.sm),
                  TextField(
                    controller: _memoCtrl,
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.textPrimary),
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: '메모를 입력하세요',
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
                    onChanged: _onMemoChanged,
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

class _TypeToggle extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _TypeToggle({
    required this.label,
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
          horizontal: AppSizes.sm,
          vertical: AppSizes.xs + 2,
        ),
        decoration: BoxDecoration(
          color: active ? AppColors.accent : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: Border.all(
            color: active ? AppColors.accent : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: active ? AppColors.background : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
