import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../../constants/app_text_styles.dart';
import '../../models/landing_texts.dart';
import '../../models/post.dart';
import '../../providers/gallery_provider.dart';
import '../../providers/landing_provider.dart';
import '../../providers/landing_texts_provider.dart';
import '../../utils/app_image.dart';
import 'widgets/image_carousel.dart';
import 'widgets/keyword_cloud_section.dart';

class LandingScreen extends ConsumerStatefulWidget {
  const LandingScreen({super.key});

  @override
  ConsumerState<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends ConsumerState<LandingScreen> {
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final landingAsync = ref.watch(landingProvider);
    final galleryAsync = ref.watch(galleryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── 스크롤 가능한 메인 컨텐츠 ──────────────────────────────
          SingleChildScrollView(
            controller: _scrollCtrl,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Hero: 16:9 이미지 캐러셀 ───────────────────────
                LayoutBuilder(
                  builder: (_, c) => SizedBox(
                    width: double.infinity,
                    height: c.maxWidth * 9 / 16,
                    child: landingAsync.when(
                      loading: () => const Center(
                        child: CircularProgressIndicator(color: AppColors.accent),
                      ),
                      error: (_, __) => const SizedBox.shrink(),
                      data: (images) => images.isEmpty
                          ? _EmptyHero()
                          : ImageCarousel(images: images),
                    ),
                  ),
                ),

                // ── 키워드 클라우드 섹션 ─────────────────────────────
                const KeywordCloudSection(),

                // ── 섹션 1: 소개 타이틀 ─────────────────────────────
                _ScrollReveal(
                  scrollController: _scrollCtrl,
                  child: _IntroSection(onWorksPressed: () => context.go('/gallery')),
                ),

                // ── 섹션 2: 최근 작업들 ─────────────────────────────
                galleryAsync.when(
                  loading: () => const SizedBox(height: 200),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (posts) => _ScrollReveal(
                    scrollController: _scrollCtrl,
                    child: _RecentWorksSection(posts: posts, onPostTap: (id) {
                      context.go('/gallery/$id');
                    }),
                  ),
                ),

                // ── 섹션 3: 철학/선언문 ─────────────────────────────
                _ScrollReveal(
                  scrollController: _scrollCtrl,
                  child: const _PhilosophySection(),
                ),

                // ── 푸터 ──────────────────────────────────────────
                _ScrollReveal(
                  scrollController: _scrollCtrl,
                  child: _Footer(onGalleryTap: () => context.go('/gallery')),
                ),
              ],
            ),
          ),

          // ── 상단 네비게이션 (고정) ──────────────────────────────────
          Positioned(
            top: 0, left: 0, right: 0,
            child: _TopNav(),
          ),
        ],
      ),
    );
  }
}

// ── 스크롤 진입 시 페이드+슬라이드업 애니메이션 ─────────────────────────────

class _ScrollReveal extends StatefulWidget {
  final Widget child;
  final ScrollController scrollController;

  const _ScrollReveal({
    required this.child,
    required this.scrollController,
  });

  @override
  State<_ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<_ScrollReveal>
    with SingleTickerProviderStateMixin {
  final _key = GlobalKey();
  late AnimationController _ctrl;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;
  bool _triggered = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _opacity = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    widget.scrollController.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void didUpdateWidget(_ScrollReveal old) {
    super.didUpdateWidget(old);
    if (old.scrollController != widget.scrollController) {
      old.scrollController.removeListener(_check);
      widget.scrollController.addListener(_check);
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_check);
    _ctrl.dispose();
    super.dispose();
  }

  void _check() {
    if (_triggered || !mounted) return;
    final ctx = _key.currentContext;
    if (ctx == null) return;
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final offset = box.localToGlobal(Offset.zero);
    final vh = MediaQuery.of(context).size.height;
    if (offset.dy < vh * 0.92) {
      _triggered = true;
      widget.scrollController.removeListener(_check);
      Future.delayed(Duration.zero, () {
        if (mounted) _ctrl.forward();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: KeyedSubtree(key: _key, child: widget.child),
      ),
    );
  }
}

// ── 섹션 위젯들 ──────────────────────────────────────────────────────────────

class _IntroSection extends ConsumerWidget {
  final VoidCallback onWorksPressed;
  const _IntroSection({required this.onWorksPressed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = ref.watch(landingTextsProvider).valueOrNull ?? LandingTexts.defaults;

    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.xxxl,
        vertical: 80,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 장식선
          Container(width: 40, height: 1, color: AppColors.accent),
          const SizedBox(height: AppSizes.xl),
          Text(
            texts.introTitle,
            style: AppTextStyles.display.copyWith(
              fontSize: 52,
              height: 1.1,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: AppSizes.xl),
          SizedBox(
            width: 480,
            child: Text(
              texts.introSubtitle,
              style: AppTextStyles.bodySecondary.copyWith(
                height: 1.8,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: AppSizes.xxxl),
          _HoverButton(
            label: 'VIEW WORKS',
            onTap: onWorksPressed,
          ),
        ],
      ),
    );
  }
}

class _RecentWorksSection extends StatelessWidget {
  final List<Post> posts;
  final void Function(String postId) onPostTap;
  const _RecentWorksSection({required this.posts, required this.onPostTap});

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) return const SizedBox.shrink();
    final shown = posts.take(3).toList();

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xxxl, vertical: 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 40, height: 1, color: AppColors.accent),
              const SizedBox(width: AppSizes.md),
              Text('SELECTED WORKS', style: AppTextStyles.label),
            ],
          ),
          const SizedBox(height: AppSizes.xxxl),
          LayoutBuilder(
            builder: (_, c) {
              final cols = c.maxWidth > 900 ? 3 : c.maxWidth > 600 ? 2 : 1;
              return Wrap(
                spacing: AppSizes.lg,
                runSpacing: AppSizes.lg,
                children: shown.asMap().entries.map((e) {
                  final w = (c.maxWidth - AppSizes.lg * (cols - 1)) / cols;
                  return SizedBox(
                    width: w,
                    child: _WorkCard(
                      post: e.value,
                      onTap: () => onPostTap(e.value.id),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _WorkCard extends StatefulWidget {
  final Post post;
  final VoidCallback onTap;
  const _WorkCard({required this.post, required this.onTap});

  @override
  State<_WorkCard> createState() => _WorkCardState();
}

class _WorkCardState extends State<_WorkCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 커버 이미지
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 220,
                transform: Matrix4.identity()
                  ..scale(_hovered ? 1.0 : 1.0),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppImage(
                      imageUrl: widget.post.coverImageUrl,
                      imageBase64: widget.post.coverImageBase64,
                      fit: BoxFit.cover,
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      color: Colors.black.withValues(
                          alpha: _hovered ? 0.15 : 0.35),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSizes.md),
            Text(
              widget.post.title.toUpperCase(),
              style: AppTextStyles.caption.copyWith(
                color: _hovered ? AppColors.accent : AppColors.textSecondary,
                letterSpacing: 1.5,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSizes.xs),
            Text(
              widget.post.createdAt.year.toString(),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textTertiary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhilosophySection extends ConsumerWidget {
  const _PhilosophySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = ref.watch(landingTextsProvider).valueOrNull ?? LandingTexts.defaults;

    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xxxl, vertical: 100),
      child: LayoutBuilder(
        builder: (_, c) {
          final isWide = c.maxWidth > 700;
          final textColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 1, color: AppColors.accent),
              const SizedBox(height: AppSizes.xl),
              Text(
                texts.philosophyQuote,
                style: AppTextStyles.display.copyWith(
                  fontSize: 32,
                  height: 1.4,
                  fontStyle: FontStyle.italic,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: AppSizes.xl),
              Text(
                texts.philosophyParagraph,
                style: AppTextStyles.bodySecondary.copyWith(
                  height: 1.9,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          );

          final imageBox = SizedBox(
            width: 340,
            height: 420,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: AppImage(
                imageUrl: texts.philosophyImageUrl,
                fit: BoxFit.cover,
              ),
            ),
          );

          return isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: textColumn),
                    const SizedBox(width: 60),
                    imageBox,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    textColumn,
                    const SizedBox(height: AppSizes.xl),
                    imageBox,
                  ],
                );
        },
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  final VoidCallback onGalleryTap;
  const _Footer({required this.onGalleryTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF080603),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.xxxl,
        vertical: AppSizes.xxxl,
      ),
      child: Row(
        children: [
          Text('ARCHITECTURE PORTFOLIO',
              style: AppTextStyles.label.copyWith(
                color: AppColors.textTertiary,
                fontSize: 11,
              )),
          const Spacer(),
          GestureDetector(
            onTap: onGalleryTap,
            child: Text('WORKS',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textTertiary,
                  letterSpacing: 2,
                )),
          ),
        ],
      ),
    );
  }
}

// ── 공통 위젯 ────────────────────────────────────────────────────────────────

class _HoverButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _HoverButton({required this.label, required this.onTap});

  @override
  State<_HoverButton> createState() => _HoverButtonState();
}

class _HoverButtonState extends State<_HoverButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.xl,
            vertical: AppSizes.sm + 4,
          ),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.accent : Colors.transparent,
            border: Border.all(
              color: _hovered ? AppColors.accent : AppColors.border,
            ),
          ),
          child: Text(
            widget.label,
            style: AppTextStyles.label.copyWith(
              color: _hovered ? AppColors.background : AppColors.textSecondary,
              letterSpacing: 3,
              fontSize: 11,
            ),
          ),
        ),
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
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.7),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        children: [
          Text('PORTFOLIO', style: AppTextStyles.label),
          const Spacer(),
          _NavLink(label: 'WORKS', onTap: () => context.go('/gallery')),
        ],
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _NavLink({required this.label, required this.onTap});

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 150),
          style: AppTextStyles.label.copyWith(
            color: _hovered ? AppColors.accent : AppColors.textSecondary,
          ),
          child: Text(widget.label),
        ),
      ),
    );
  }
}

class _EmptyHero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('ARCHITECTURE PORTFOLIO', style: AppTextStyles.display),
            const SizedBox(height: AppSizes.md),
            Text('관리자 페이지에서 이미지를 추가해주세요',
                style: AppTextStyles.bodySecondary),
          ],
        ),
      ),
    );
  }
}
