import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../../constants/app_text_styles.dart';
import '../../providers/gallery_provider.dart';
import '../../utils/responsive.dart';
import 'widgets/post_section_widget.dart';

class DetailScreen extends ConsumerWidget {
  final String postId;

  const DetailScreen({super.key, required this.postId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(galleryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: postsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
        error: (e, _) => Center(child: Text('오류가 발생했습니다', style: AppTextStyles.body)),
        data: (posts) {
          final post = posts.where((p) => p.id == postId).firstOrNull;
          if (post == null) {
            return Center(child: Text('게시글을 찾을 수 없습니다', style: AppTextStyles.body));
          }

          final sections = [...post.sections]
            ..sort((a, b) => a.order.compareTo(b.order));

          return CustomScrollView(
            slivers: [
              // 앱바
              SliverAppBar(
                backgroundColor: AppColors.background,
                foregroundColor: AppColors.textPrimary,
                elevation: 0,
                pinned: true,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios, size: 18),
                  onPressed: () => context.canPop() ? context.pop() : context.go('/gallery'),
                ),
                title: Text('WORKS', style: AppTextStyles.label),
                centerTitle: false,
              ),
              // 콘텐츠
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: Responsive.contentMaxWidth(context),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.xl,
                        vertical: AppSizes.xxl,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(post.title, style: AppTextStyles.headline),
                          const SizedBox(height: AppSizes.sm),
                          Text(
                            _formatDate(post.createdAt),
                            style: AppTextStyles.caption,
                          ),
                          const SizedBox(height: AppSizes.xxl),
                          const Divider(color: AppColors.border),
                          const SizedBox(height: AppSizes.xl),
                          ...sections.map(
                            (s) => PostSectionWidget(section: s),
                          ),
                          const SizedBox(height: AppSizes.xxxl),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.year}.${dt.month.toString().padLeft(2, '0')}.${dt.day.toString().padLeft(2, '0')}';
  }
}
