import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../constants/app_text_styles.dart';
import '../models/book_page.dart';
import '../models/keyword.dart';
import '../screens/landing/widgets/cork_board_dialog.dart';
import 'app_image.dart';

class AppDialog {
  AppDialog._();

  static Future<bool> showConfirm(
    BuildContext context, {
    required String message,
    String confirmLabel = '확인',
    String cancelLabel = '취소',
  }) async {
    final result = await _showOverlay<bool>(
      context,
      child: _ConfirmDialog(
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
      ),
    );
    return result ?? false;
  }

  static void showBookPopup(BuildContext context, List<BookPage> pages) {
    if (pages.isEmpty) return;
    _showOverlay<void>(context, child: _BookPopup(pages: pages));
  }

  static void showCorkBoard(BuildContext context, Keyword keyword) {
    if (keyword.polaroids.isEmpty) return;
    _showOverlay<void>(context, child: CorkBoardDialog(keyword: keyword));
  }

  static Future<T?> _showOverlay<T>(BuildContext context, {required Widget child}) {
    final completer = _OverlayCompleter<T>();
    final notifier = _ResultNotifier<T>();
    late OverlayEntry entry;

    notifier.onResult = (v) {
      if (entry.mounted) entry.remove();
      completer.complete(v);
    };
    notifier.onCancel = () {
      if (entry.mounted) entry.remove();
      completer.complete(null);
    };

    entry = OverlayEntry(
      builder: (_) => _ResultNotifierScope<T>(
        notifier: notifier,
        child: _DialogShell(onDismiss: notifier.onCancel!, child: child),
      ),
    );

    Overlay.of(context).insert(entry);
    return completer.future;
  }
}

// ── Overlay Infrastructure ───────────────────────────────────────────────────

class _OverlayCompleter<T> {
  final _c = Completer<T?>();
  Future<T?> get future => _c.future;
  void complete(T? v) { if (!_c.isCompleted) _c.complete(v); }
}

class _ResultNotifier<T> {
  void Function(T)? onResult;
  VoidCallback? onCancel;
}

class _ResultNotifierScope<T> extends InheritedWidget {
  final _ResultNotifier<T> notifier;
  const _ResultNotifierScope({required this.notifier, required super.child});
  static _ResultNotifier<T>? of<T>(BuildContext ctx) =>
      ctx.dependOnInheritedWidgetOfExactType<_ResultNotifierScope<T>>()?.notifier;
  @override
  bool updateShouldNotify(_ResultNotifierScope old) => false;
}

class _DialogShell extends StatelessWidget {
  final Widget child;
  final VoidCallback onDismiss;
  const _DialogShell({required this.child, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.65),
      child: GestureDetector(
        onTap: onDismiss,
        child: SizedBox.expand(
          child: Center(
            child: GestureDetector(onTap: () {}, child: child),
          ),
        ),
      ),
    );
  }
}

// ── Confirm Dialog ───────────────────────────────────────────────────────────

class _ConfirmDialog extends StatelessWidget {
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  const _ConfirmDialog({
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 360,
      padding: const EdgeInsets.all(AppSizes.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: AppTextStyles.body, textAlign: TextAlign.center),
          const SizedBox(height: AppSizes.xl),
          Row(children: [
            Expanded(
              child: _Btn(
                label: cancelLabel,
                filled: false,
                onTap: () =>
                    _ResultNotifierScope.of<bool>(context)?.onCancel?.call(),
              ),
            ),
            const SizedBox(width: AppSizes.sm),
            Expanded(
              child: _Btn(
                label: confirmLabel,
                filled: true,
                onTap: () =>
                    _ResultNotifierScope.of<bool>(context)?.onResult?.call(true),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool filled;
  const _Btn({required this.label, required this.onTap, required this.filled});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.sm + AppSizes.xs),
        decoration: BoxDecoration(
          color: filled ? AppColors.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: filled ? null : Border.all(color: AppColors.border),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyles.bodySecondary.copyWith(
            color: filled ? AppColors.background : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

// ── Book Popup — 양쪽 페이지 펼침 + 3D 페이지 플립 ──────────────────────────

class _BookPopup extends StatefulWidget {
  final List<BookPage> pages;
  const _BookPopup({required this.pages});

  @override
  State<_BookPopup> createState() => _BookPopupState();
}

class _BookPopupState extends State<_BookPopup>
    with SingleTickerProviderStateMixin {
  int _spread = 0;      // 현재 펼침 인덱스
  int _prevSpread = 0;
  bool _isFlipping = false;
  bool _flipForward = true;

  late AnimationController _ctrl;
  late Animation<double> _anim;

  // 색상
  static const _pageBg    = Color(0xFFF5F0E8);
  static const _pageText  = Color(0xFF1A1208);
  static const _bindingBg = Color(0xFF110D08);
  static const _spineLine = Color(0xFFD4C9A8);

  List<BookPage> get _pages =>
      [...widget.pages]..sort((a, b) => a.order.compareTo(b.order));

  int get _totalSpreads => (_pages.length / 2).ceil();

  /// spread의 왼쪽/오른쪽 페이지 반환 (없으면 null)
  BookPage? _pageAt(int spread, {required bool left}) {
    final idx = left ? spread * 2 : spread * 2 + 1;
    final p = _pages;
    return idx < p.length ? p[idx] : null;
  }

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
    _ctrl.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        setState(() => _isFlipping = false);
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _goForward() {
    if (_isFlipping || _spread >= _totalSpreads - 1) return;
    setState(() {
      _prevSpread = _spread;
      _spread++;
      _flipForward = true;
      _isFlipping = true;
    });
    _ctrl.forward(from: 0);
  }

  void _goBackward() {
    if (_isFlipping || _spread <= 0) return;
    setState(() {
      _prevSpread = _spread;
      _spread--;
      _flipForward = false;
      _isFlipping = true;
    });
    _ctrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final hasPrev = _spread > 0;
    final hasNext = _spread < _totalSpreads - 1;
    final pages = _pages;
    // 현재 페이지 번호 표시 (1-based)
    final leftNum  = _spread * 2 + 1;
    final rightNum = _spread * 2 + 2;
    final total    = pages.length;

    return Container(
      width: 1060,
      height: 650,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.7),
            blurRadius: 64,
            spreadRadius: 8,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Row(
          children: [
            // ── 책 표지 바인딩 (왼쪽 가장자리) ──────────────────
            Container(
              width: 28,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xFF080503), _bindingBg, Color(0xFF1E1608)],
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 5),
                      color: AppColors.accent.withValues(alpha: 0.5)),
                  const Spacer(),
                  RotatedBox(
                    quarterTurns: 1,
                    child: Text(
                      'ARCHITECTURE PORTFOLIO',
                      style: TextStyle(
                        fontSize: 8,
                        color: AppColors.accent.withValues(alpha: 0.5),
                        letterSpacing: 3,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 5),
                      color: AppColors.accent.withValues(alpha: 0.5)),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            // 바인딩 그림자
            Container(
              width: 12,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.45),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            // ── 책 펼침 영역 ────────────────────────────────────
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final halfW = constraints.maxWidth / 2;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      // 페이지 콘텐츠 (애니메이션 포함)
                      AnimatedBuilder(
                        animation: _anim,
                        builder: (ctx, _) =>
                            _buildContent(halfW, constraints.maxHeight),
                      ),
                      // 중앙 척추 선 (그림자 효과)
                      Positioned(
                        left: halfW - 8,
                        width: 16,
                        top: 0,
                        bottom: 0,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.black.withValues(alpha: 0.18),
                                _spineLine.withValues(alpha: 0.12),
                                Colors.black.withValues(alpha: 0.10),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // 페이지 번호 (하단 중앙)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 36,
                          color: _pageBg,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (leftNum <= total)
                                Text('$leftNum',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: _pageText.withValues(alpha: 0.4),
                                        letterSpacing: 1)),
                              if (leftNum <= total && rightNum <= total)
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  child: Text('—',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: _pageText.withValues(alpha: 0.25))),
                                ),
                              if (rightNum <= total)
                                Text('$rightNum',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: _pageText.withValues(alpha: 0.4),
                                        letterSpacing: 1)),
                              Text('  /  $total',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: _pageText.withValues(alpha: 0.25),
                                      letterSpacing: 1)),
                            ],
                          ),
                        ),
                      ),
                      // 이전 버튼 (왼쪽)
                      if (hasPrev)
                        Positioned(
                          left: 0, top: 0, bottom: 36, width: 52,
                          child: _NavZone(
                            icon: Icons.chevron_left,
                            onTap: _goBackward,
                          ),
                        ),
                      // 다음 버튼 (오른쪽)
                      if (hasNext)
                        Positioned(
                          right: 0, top: 0, bottom: 36, width: 52,
                          child: _NavZone(
                            icon: Icons.chevron_right,
                            onTap: _goForward,
                            fromRight: true,
                          ),
                        ),
                      // 닫기 버튼
                      Positioned(
                        top: 10, right: 10,
                        child: GestureDetector(
                          onTap: () =>
                              _ResultNotifierScope.of<void>(context)
                                  ?.onCancel
                                  ?.call(),
                          child: Container(
                            width: 26, height: 26,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.08),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close,
                                size: 13, color: AppColors.textTertiary),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(double halfW, double totalH) {
    if (!_isFlipping) {
      return _buildStaticSpread(_spread, halfW);
    }

    final v       = _anim.value;
    final phase1  = (v * 2).clamp(0.0, 1.0);
    final phase2  = ((v - 0.5) * 2).clamp(0.0, 1.0);

    if (_flipForward) {
      // 앞으로 넘기기: 현재 오른쪽 페이지가 왼쪽으로 접힘
      final prevLeft  = _pageAt(_prevSpread, left: true);
      final prevRight = _pageAt(_prevSpread, left: false);
      final newLeft   = _pageAt(_spread, left: true);
      final newRight  = _pageAt(_spread, left: false);

      return Stack(
        fit: StackFit.expand,
        children: [
          // 배경: 새 오른쪽 페이지 (항상 보임)
          Positioned(left: halfW, right: 0, top: 0, bottom: 0,
              child: _buildPage(newRight)),
          // 배경: 이전 왼쪽 페이지 (phase1 동안 정적)
          Positioned(left: 0, width: halfW, top: 0, bottom: 0,
              child: _buildPage(prevLeft)),

          // Phase 1: 이전 오른쪽 페이지가 척추(왼쪽 가장자리) 기준 접힘
          if (phase1 < 1.0)
            Positioned(
              left: halfW, right: 0, top: 0, bottom: 0,
              child: Transform(
                alignment: Alignment.centerLeft,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(pi / 2 * phase1),
                child: _buildPage(prevRight, shadow: phase1, shadowFromRight: false),
              ),
            ),

          // Phase 2: 새 왼쪽 페이지가 척추(오른쪽 가장자리) 기준 펼쳐짐
          if (phase2 > 0)
            Positioned(
              left: 0, width: halfW, top: 0, bottom: 0,
              child: Transform(
                alignment: Alignment.centerRight,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(-pi / 2 * (1 - phase2)),
                child: _buildPage(newLeft, shadow: 1 - phase2, shadowFromRight: true),
              ),
            ),
        ],
      );
    } else {
      // 뒤로 넘기기: 현재 왼쪽 페이지가 오른쪽으로 접힘
      final prevLeft  = _pageAt(_prevSpread, left: true);
      final prevRight = _pageAt(_prevSpread, left: false);
      final newLeft   = _pageAt(_spread, left: true);
      final newRight  = _pageAt(_spread, left: false);

      return Stack(
        fit: StackFit.expand,
        children: [
          Positioned(left: 0, width: halfW, top: 0, bottom: 0,
              child: _buildPage(newLeft)),
          Positioned(left: halfW, right: 0, top: 0, bottom: 0,
              child: _buildPage(prevRight)),

          if (phase1 < 1.0)
            Positioned(
              left: 0, width: halfW, top: 0, bottom: 0,
              child: Transform(
                alignment: Alignment.centerRight,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(-pi / 2 * phase1),
                child: _buildPage(prevLeft, shadow: phase1, shadowFromRight: true),
              ),
            ),

          if (phase2 > 0)
            Positioned(
              left: halfW, right: 0, top: 0, bottom: 0,
              child: Transform(
                alignment: Alignment.centerLeft,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(pi / 2 * (1 - phase2)),
                child: _buildPage(newRight, shadow: 1 - phase2, shadowFromRight: false),
              ),
            ),
        ],
      );
    }
  }

  Widget _buildStaticSpread(int spread, double halfW) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(left: 0, width: halfW, top: 0, bottom: 0,
            child: _buildPage(_pageAt(spread, left: true))),
        Positioned(left: halfW, right: 0, top: 0, bottom: 0,
            child: _buildPage(_pageAt(spread, left: false))),
      ],
    );
  }

  /// 단일 페이지 위젯 (null이면 빈 페이지)
  Widget _buildPage(
    BookPage? page, {
    double shadow = 0,
    bool shadowFromRight = false,
  }) {
    return Stack(
      fit: StackFit.expand,
      children: [
        page != null
            ? _BookPageContent(page: page, pageBg: _pageBg, pageText: _pageText)
            : Container(color: _pageBg),
        if (shadow > 0)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: shadowFromRight
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    end: shadowFromRight
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.45 * shadow),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ── 페이지 콘텐츠 ────────────────────────────────────────────────────────────

class _BookPageContent extends StatelessWidget {
  final BookPage page;
  final Color pageBg;
  final Color pageText;
  const _BookPageContent({
    required this.page,
    required this.pageBg,
    required this.pageText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: pageBg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.xl, AppSizes.lg, AppSizes.xl, AppSizes.xxxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (page.imageUrl != null ||
                (page.imageBase64 != null && page.imageBase64!.isNotEmpty)) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: AppImage(
                  imageUrl: page.imageUrl,
                  imageBase64: page.imageBase64,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: AppSizes.md),
            ],
            if (page.text.isNotEmpty)
              SelectableText(
                page.text,
                style: TextStyle(
                  color: pageText,
                  fontSize: 13.5,
                  height: 1.9,
                  letterSpacing: 0.2,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── 이전/다음 클릭 영역 ──────────────────────────────────────────────────────

class _NavZone extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool fromRight;
  const _NavZone({
    required this.icon,
    required this.onTap,
    this.fromRight = false,
  });

  @override
  State<_NavZone> createState() => _NavZoneState();
}

class _NavZoneState extends State<_NavZone> {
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
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: widget.fromRight
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              end: widget.fromRight
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              colors: [
                Colors.black.withValues(alpha: _hovered ? 0.10 : 0.0),
                Colors.transparent,
              ],
            ),
          ),
          child: Center(
            child: AnimatedOpacity(
              opacity: _hovered ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 150),
              child: Icon(
                widget.icon,
                size: 30,
                color: const Color(0xFF1A1208).withValues(alpha: 0.35),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
