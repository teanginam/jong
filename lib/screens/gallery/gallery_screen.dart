import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../../constants/app_text_styles.dart';
import '../../providers/gallery_provider.dart';
import '../../utils/responsive.dart';
import 'widgets/post_card.dart';

class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(galleryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _TopNav(),
          Expanded(
            child: postsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              ),
              error: (e, _) => Center(
                child: Text('오류가 발생했습니다', style: AppTextStyles.body),
              ),
              data: (posts) => posts.isEmpty
                  ? _EmptyGallery()
                  : _PostGrid(posts: posts),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopNav extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.topBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.go('/'),
            child: Text('PORTFOLIO', style: AppTextStyles.label),
          ),
          const SizedBox(width: AppSizes.xl),
          Text('WORKS', style: AppTextStyles.label.copyWith(color: AppColors.accent)),
          const Spacer(),
        ],
      ),
    );
  }
}

class _PostGrid extends StatelessWidget {
  final List posts;
  const _PostGrid({required this.posts});

  @override
  Widget build(BuildContext context) {
    final columns = Responsive.galleryColumns(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.xl),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: Responsive.contentMaxWidth(context)),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: AppSizes.md,
              mainAxisSpacing: AppSizes.md,
              childAspectRatio: 0.75,
            ),
            itemCount: posts.length,
            itemBuilder: (context, i) {
              final post = posts[i];
              return PostCard(
                post: post,
                onTap: () => context.go('/gallery/${post.id}'),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _EmptyGallery extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.photo_library_outlined, color: AppColors.textTertiary, size: 64),
          const SizedBox(height: AppSizes.lg),
          Text('게시글이 없습니다', style: AppTextStyles.bodySecondary),
          const SizedBox(height: AppSizes.sm),
          Text('관리자 페이지에서 게시글을 추가해주세요', style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
