import 'dart:convert';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// 네트워크 URL / base64 / 플레이스홀더를 통합 표시하는 이미지 위젯.
/// imageUrl이 있으면 우선 사용, 없으면 imageBase64를 사용합니다.
class AppImage extends StatelessWidget {
  final String? imageUrl;
  final String? imageBase64;
  final BoxFit fit;
  final double? width;
  final double? height;

  const AppImage({
    super.key,
    this.imageUrl,
    this.imageBase64,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(
        imageUrl!,
        fit: fit,
        width: width,
        height: height,
        loadingBuilder: (_, child, progress) {
          if (progress == null) return child;
          return _loading();
        },
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }
    if (imageBase64 != null && imageBase64!.isNotEmpty) {
      return Image.memory(
        base64Decode(imageBase64!),
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _loading() => Container(
        color: AppColors.surfaceVariant,
        width: width,
        height: height,
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              color: AppColors.accent,
              strokeWidth: 2,
            ),
          ),
        ),
      );

  Widget _placeholder() => Container(
        color: AppColors.surfaceVariant,
        width: width,
        height: height,
        child: const Center(
          child: Icon(Icons.broken_image_outlined,
              color: AppColors.textTertiary, size: 32),
        ),
      );
}
