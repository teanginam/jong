import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/keyword.dart';
import '../../../providers/keyword_provider.dart';
import '../../../utils/app_dialog.dart';

class KeywordCloudSection extends ConsumerStatefulWidget {
  const KeywordCloudSection({super.key});

  @override
  ConsumerState<KeywordCloudSection> createState() => _KeywordCloudSectionState();
}

class _KeywordCloudSectionState extends ConsumerState<KeywordCloudSection> {
  final _mousePosition = ValueNotifier<Offset>(Offset.zero);
  final _stackKey = GlobalKey();

  static const double _sectionHeight = 700;

  @override
  void dispose() {
    _mousePosition.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keywordsAsync = ref.watch(keywordProvider);

    return keywordsAsync.when(
      loading: () => const SizedBox(height: _sectionHeight),
      error: (_, __) => const SizedBox(height: _sectionHeight),
      data: (keywords) {
        if (keywords.isEmpty) return const SizedBox(height: _sectionHeight);

        return Container(
          width: double.infinity,
          height: _sectionHeight,
          color: Colors.white,
          child: Listener(
            onPointerHover: (event) {
              final box = _stackKey.currentContext?.findRenderObject() as RenderBox?;
              if (box == null) return;
              _mousePosition.value = box.globalToLocal(event.position);
            },
            child: LayoutBuilder(
              builder: (_, constraints) {
                final size = Size(constraints.maxWidth, _sectionHeight);
                return Stack(
                  key: _stackKey,
                  clipBehavior: Clip.hardEdge,
                  children: [
                    for (final kw in keywords)
                      if (kw.isFleeing)
                        _FleeingKeyword(
                          key: ValueKey(kw.id),
                          keyword: kw,
                          mousePosition: _mousePosition,
                          stackSize: size,
                        )
                      else
                        _StaticKeyword(
                          key: ValueKey(kw.id),
                          keyword: kw,
                          stackSize: size,
                          onTap: () => AppDialog.showCorkBoard(context, kw),
                        ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

// ── 고정 키워드 ─────────────────────────────────────────────────────────────

class _StaticKeyword extends StatefulWidget {
  final Keyword keyword;
  final Size stackSize;
  final VoidCallback onTap;

  const _StaticKeyword({
    super.key,
    required this.keyword,
    required this.stackSize,
    required this.onTap,
  });

  @override
  State<_StaticKeyword> createState() => _StaticKeywordState();
}

class _StaticKeywordState extends State<_StaticKeyword> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final kw = widget.keyword;
    final left = kw.xPercent * widget.stackSize.width;
    final top = kw.yPercent * widget.stackSize.height;

    return Positioned(
      left: left,
      top: top,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 180),
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: kw.fontSize,
              color: _hovered ? const Color(0xFF555555) : const Color(0xFF0D0D0D),
              fontWeight: FontWeight.w300,
              letterSpacing: 1.5,
              decoration: _hovered ? TextDecoration.underline : TextDecoration.none,
              decorationColor: const Color(0xFF0D0D0D),
            ),
            child: Text(kw.text),
          ),
        ),
      ),
    );
  }
}

// ── 도망 키워드 (Ticker-based physics) ───────────────────────────────────────

class _FleeingKeyword extends StatefulWidget {
  final Keyword keyword;
  final ValueNotifier<Offset> mousePosition;
  final Size stackSize;

  const _FleeingKeyword({
    super.key,
    required this.keyword,
    required this.mousePosition,
    required this.stackSize,
  });

  @override
  State<_FleeingKeyword> createState() => _FleeingKeywordState();
}

class _FleeingKeywordState extends State<_FleeingKeyword>
    with SingleTickerProviderStateMixin {
  late double _x;
  late double _y;
  double _vx = 0;
  double _vy = 0;
  late final Ticker _ticker;

  late final double _actualFontSize;
  late final double _rotation;
  late final double _opacity;

  static const double _repelRadius = 160.0;
  static const double _springK = 0.055;
  static const double _repelStrength = 28.0;
  static const double _damping = 0.80;

  @override
  void initState() {
    super.initState();
    _x = widget.keyword.xPercent * widget.stackSize.width;
    _y = widget.keyword.yPercent * widget.stackSize.height;

    final hash = widget.keyword.id.hashCode.abs();
    final rng = Random(hash);
    final range = widget.keyword.maxFontSize - widget.keyword.fontSize;
    _actualFontSize = widget.keyword.fontSize + rng.nextDouble() * range;
    _rotation = (rng.nextDouble() * 16.0) - 8.0;
    _opacity = 0.45 + rng.nextDouble() * 0.4;

    _ticker = createTicker(_tick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _tick(Duration _) {
    final size = widget.stackSize;
    final homeX = widget.keyword.xPercent * size.width;
    final homeY = widget.keyword.yPercent * size.height;
    final mouse = widget.mousePosition.value;

    // Spring force toward home position
    double ax = (homeX - _x) * _springK;
    double ay = (homeY - _y) * _springK;

    // Circular repel force from mouse
    final dx = _x - mouse.dx;
    final dy = _y - mouse.dy;
    final dist = sqrt(dx * dx + dy * dy);
    if (dist < _repelRadius && dist > 0) {
      final t = (_repelRadius - dist) / _repelRadius;
      final force = t * t * _repelStrength; // quadratic falloff
      ax += (dx / dist) * force;
      ay += (dy / dist) * force;
    }

    // Integrate with damping
    _vx = (_vx + ax) * _damping;
    _vy = (_vy + ay) * _damping;

    final nx = (_x + _vx).clamp(0.0, size.width - 80.0);
    final ny = (_y + _vy).clamp(0.0, size.height - 40.0);

    if ((nx - _x).abs() > 0.3 || (ny - _y).abs() > 0.3) {
      setState(() {
        _x = nx;
        _y = ny;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _x,
      top: _y,
      child: Transform.rotate(
        angle: _rotation * pi / 180,
        child: Text(
          widget.keyword.text,
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: _actualFontSize,
            color: Color(0xFF0D0D0D).withValues(alpha: _opacity),
            fontWeight: FontWeight.w200,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
