import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../../constants/app_text_styles.dart';
import '../../providers/admin_provider.dart';
import 'widgets/admin_image_list.dart';
import 'widgets/admin_keyword_editor.dart';
import 'widgets/admin_keyword_list.dart';
import 'widgets/admin_point_editor.dart';
import 'widgets/admin_post_list.dart';
import 'widgets/admin_texts_editor.dart';

class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adminState = ref.watch(adminProvider);
    final isTextsTab = adminState.selectedTab == 3;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _AdminTopBar(),
          const Divider(color: AppColors.border, height: 1),
          Expanded(
            child: isTextsTab
                // 텍스트 탭: 사이드바 없이 전체 너비
                ? Row(
                    children: [
                      Container(
                        width: AppSizes.sidebarWidth,
                        color: AppColors.surface,
                        child: _TabBar(
                          selectedTab: adminState.selectedTab,
                          onTabChanged: (i) => ref.read(adminProvider.notifier).setTab(i),
                        ),
                      ),
                      const VerticalDivider(color: AppColors.border, width: 1),
                      const Expanded(child: AdminTextsEditor()),
                    ],
                  )
                : Row(
                    children: [
                      // 사이드바
                      Container(
                        width: AppSizes.sidebarWidth,
                        color: AppColors.surface,
                        child: Column(
                          children: [
                            _TabBar(
                              selectedTab: adminState.selectedTab,
                              onTabChanged: (i) =>
                                  ref.read(adminProvider.notifier).setTab(i),
                            ),
                            const Divider(color: AppColors.border, height: 1),
                            Expanded(
                              child: switch (adminState.selectedTab) {
                                0 => const AdminImageList(),
                                1 => const AdminPostList(),
                                2 => const AdminKeywordList(),
                                _ => const SizedBox.shrink(),
                              },
                            ),
                          ],
                        ),
                      ),
                      const VerticalDivider(color: AppColors.border, width: 1),
                      // 메인 편집 영역
                      Expanded(
                        child: switch (adminState.selectedTab) {
                          0 => const AdminPointEditor(),
                          1 => const _PostEditorPlaceholder(),
                          2 => const AdminKeywordEditor(),
                          _ => const SizedBox.shrink(),
                        },
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _AdminTopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.topBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
      color: AppColors.surface,
      child: Row(
        children: [
          Text('ADMIN', style: AppTextStyles.label),
          const SizedBox(width: AppSizes.sm),
          Text('관리자 페이지', style: AppTextStyles.caption),
          const Spacer(),
          GestureDetector(
            onTap: () => context.go('/'),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.md,
                vertical: AppSizes.xs + 2,
              ),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
              child: Text('사이트 보기', style: AppTextStyles.caption),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  final int selectedTab;
  final ValueChanged<int> onTabChanged;

  const _TabBar({required this.selectedTab, required this.onTabChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Tab(label: '랜딩', selected: selectedTab == 0, onTap: () => onTabChanged(0)),
        _Tab(label: '게시글', selected: selectedTab == 1, onTap: () => onTabChanged(1)),
        _Tab(label: '키워드', selected: selectedTab == 2, onTap: () => onTabChanged(2)),
        _Tab(label: '텍스트', selected: selectedTab == 3, onTap: () => onTabChanged(3)),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Tab({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
          decoration: BoxDecoration(
            color: selected ? AppColors.background : Colors.transparent,
            border: Border(
              bottom: BorderSide(
                color: selected ? AppColors.accent : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: selected ? AppColors.accent : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _PostEditorPlaceholder extends StatelessWidget {
  const _PostEditorPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(Icons.edit_note, color: AppColors.textTertiary, size: 64),
    );
  }
}
