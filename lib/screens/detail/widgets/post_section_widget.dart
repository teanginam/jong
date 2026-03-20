import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_sizes.dart';
import '../../../constants/app_text_styles.dart';
import '../../../models/post_section.dart';

class PostSectionWidget extends StatelessWidget {
  final PostSection section;

  const PostSectionWidget({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    return switch (section.type) {
      PostSectionType.text => _TextSection(text: section.text ?? ''),
      PostSectionType.image => _ImageSection(base64: section.imageBase64),
    };
  }
}

class _TextSection extends StatelessWidget {
  final String text;
  const _TextSection({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
      child: SelectableText(text, style: AppTextStyles.body),
    );
  }
}

class _ImageSection extends StatelessWidget {
  final String? base64;
  const _ImageSection({this.base64});

  @override
  Widget build(BuildContext context) {
    if (base64 == null || base64!.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        child: Image.memory(
          base64Decode(base64!),
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            height: 200,
            color: AppColors.surfaceVariant,
            child: const Icon(Icons.broken_image, color: AppColors.textTertiary),
          ),
        ),
      ),
    );
  }
}
