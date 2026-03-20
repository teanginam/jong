import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_sizes.dart';
import '../../../constants/app_text_styles.dart';
import '../../../models/landing_texts.dart';
import '../../../providers/landing_texts_provider.dart';
import '../../../utils/app_notification.dart';

class AdminTextsEditor extends ConsumerStatefulWidget {
  const AdminTextsEditor({super.key});

  @override
  ConsumerState<AdminTextsEditor> createState() => _AdminTextsEditorState();
}

class _AdminTextsEditorState extends ConsumerState<AdminTextsEditor> {
  late TextEditingController _introTitleCtrl;
  late TextEditingController _introSubtitleCtrl;
  late TextEditingController _philosophyQuoteCtrl;
  late TextEditingController _philosophyParagraphCtrl;
  late TextEditingController _philosophyImageUrlCtrl;

  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _introTitleCtrl = TextEditingController();
    _introSubtitleCtrl = TextEditingController();
    _philosophyQuoteCtrl = TextEditingController();
    _philosophyParagraphCtrl = TextEditingController();
    _philosophyImageUrlCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _introTitleCtrl.dispose();
    _introSubtitleCtrl.dispose();
    _philosophyQuoteCtrl.dispose();
    _philosophyParagraphCtrl.dispose();
    _philosophyImageUrlCtrl.dispose();
    super.dispose();
  }

  void _initControllers(LandingTexts texts) {
    _introTitleCtrl.text = texts.introTitle;
    _introSubtitleCtrl.text = texts.introSubtitle;
    _philosophyQuoteCtrl.text = texts.philosophyQuote;
    _philosophyParagraphCtrl.text = texts.philosophyParagraph;
    _philosophyImageUrlCtrl.text = texts.philosophyImageUrl;
    _initialized = true;
  }

  Future<void> _save() async {
    final updated = LandingTexts(
      introTitle: _introTitleCtrl.text,
      introSubtitle: _introSubtitleCtrl.text,
      philosophyQuote: _philosophyQuoteCtrl.text,
      philosophyParagraph: _philosophyParagraphCtrl.text,
      philosophyImageUrl: _philosophyImageUrlCtrl.text,
    );
    await ref.read(landingTextsProvider.notifier).updateTexts(updated);
    if (mounted) {
      AppNotification.show(context, '텍스트가 저장되었습니다.', type: NotificationType.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textsAsync = ref.watch(landingTextsProvider);

    return textsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
      error: (e, _) => Center(child: Text('오류', style: AppTextStyles.body)),
      data: (texts) {
        if (!_initialized) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _initControllers(texts));
          });
        }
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
                  Text('랜딩 텍스트 편집', style: AppTextStyles.bodySecondary),
                  const Spacer(),
                  _SaveButton(onTap: _save),
                ],
              ),
            ),
            const Divider(color: AppColors.border, height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.xl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionLabel('INTRO 섹션'),
                      const SizedBox(height: AppSizes.sm),
                      _FieldLabel('제목 (줄바꿈에 \\n 사용)'),
                      const SizedBox(height: AppSizes.xs),
                      _textField(_introTitleCtrl, '제목 입력', maxLines: 2),
                      const SizedBox(height: AppSizes.md),
                      _FieldLabel('서브타이틀'),
                      const SizedBox(height: AppSizes.xs),
                      _textField(_introSubtitleCtrl, '서브타이틀 입력', maxLines: 3),
                      const SizedBox(height: AppSizes.xxl),
                      _SectionLabel('PHILOSOPHY 섹션'),
                      const SizedBox(height: AppSizes.sm),
                      _FieldLabel('인용구'),
                      const SizedBox(height: AppSizes.xs),
                      _textField(_philosophyQuoteCtrl, '인용구 입력', maxLines: 2),
                      const SizedBox(height: AppSizes.md),
                      _FieldLabel('본문 단락'),
                      const SizedBox(height: AppSizes.xs),
                      _textField(_philosophyParagraphCtrl, '본문 입력', maxLines: 5),
                      const SizedBox(height: AppSizes.md),
                      _FieldLabel('사이드 이미지 URL'),
                      const SizedBox(height: AppSizes.xs),
                      _textField(_philosophyImageUrlCtrl, 'https://...'),
                      const SizedBox(height: AppSizes.xxxl),
                      SizedBox(
                        width: double.infinity,
                        child: _SaveButton(onTap: _save, large: true),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _textField(TextEditingController ctrl, String hint, {int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      style: AppTextStyles.bodySecondary,
      maxLines: maxLines,
      decoration: InputDecoration(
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
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 3, height: 16, color: AppColors.accent),
        const SizedBox(width: AppSizes.sm),
        Text(
          text,
          style: AppTextStyles.label,
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppTextStyles.caption);
  }
}

class _SaveButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool large;
  const _SaveButton({required this.onTap, this.large = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSizes.lg,
          vertical: large ? AppSizes.md : AppSizes.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        ),
        child: Center(
          child: Text(
            '저장',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.background,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
