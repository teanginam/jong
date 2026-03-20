import 'dart:math';

import 'package:flutter/material.dart';
import '../../../models/polaroid.dart';
import '../../../utils/app_image.dart';

// ── 폴라로이드 카드 ───────────────────────────────────────────────────────────

class PolaroidCard extends StatelessWidget {
  final Polaroid polaroid;
  final bool expanded;
  final double grayscaleOpacity;

  const PolaroidCard({
    super.key,
    required this.polaroid,
    this.expanded = false,
    this.grayscaleOpacity = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final width = expanded ? 380.0 : 180.0;
    final imageHeight = expanded ? 260.0 : 130.0;

    return Container(
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: expanded
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.30),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 이미지 영역 (컬러 + 그레이스케일 레이어)
            SizedBox(
              width: width - 20,
              height: imageHeight,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AppImage(
                      imageUrl: polaroid.imageUrl,
                      imageBase64: polaroid.imageBase64,
                      fit: BoxFit.cover,
                      width: width - 20,
                      height: imageHeight,
                    ),
                  ),
                  if (!expanded && grayscaleOpacity > 0)
                    Positioned.fill(
                      child: Opacity(
                        opacity: grayscaleOpacity,
                        child: ColorFiltered(
                          colorFilter: const ColorFilter.matrix([
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0, 0, 0, 1, 0,
                          ]),
                          child: AppImage(
                            imageUrl: polaroid.imageUrl,
                            imageBase64: polaroid.imageBase64,
                            fit: BoxFit.cover,
                            width: width - 20,
                            height: imageHeight,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // 캡션 영역
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: SizedBox(
                height: expanded ? null : 30,
                child: Text(
                  polaroid.memo,
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: expanded ? 14 : 11,
                    color: const Color(0xFF1A1A1A),
                    height: 1.4,
                  ),
                  maxLines: expanded ? null : 2,
                  overflow: expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 압정 아이콘 ──────────────────────────────────────────────────────────────

class Thumbtack extends StatelessWidget {
  const Thumbtack({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFFFF5555), Color(0xFFAA1111)],
          center: Alignment(-0.3, -0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 4,
            offset: const Offset(1, 2),
          ),
        ],
      ),
    );
  }
}

// ── 폴라로이드 + 압정 (코르크 보드용, 호버 애니메이션 포함) ──────────────────

class PinnedPolaroid extends StatefulWidget {
  final Polaroid polaroid;
  final VoidCallback onTap;
  final int index;

  const PinnedPolaroid({
    super.key,
    required this.polaroid,
    required this.onTap,
    this.index = 0,
  });

  @override
  State<PinnedPolaroid> createState() => _PinnedPolaroidState();
}

class _PinnedPolaroidState extends State<PinnedPolaroid>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  // CSS nth-child 패턴: 4n+1: -5°, 4n+2: 5°, 4n+3: -3°, 4n+4: 3°
  static const _rotationsDeg = [-5.0, 5.0, -3.0, 3.0];

  double get _baseRotationRad =>
      _rotationsDeg[widget.index % 4] * pi / 180;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _ctrl.forward(),
      onExit: (_) => _ctrl.reverse(),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) {
            final rotation = _baseRotationRad * (1.0 - _ctrl.value);
            final scale = 1.0 + 0.25 * _ctrl.value;
            final grayscale = 1.0 - _ctrl.value;

            return Transform.scale(
              scale: scale,
              child: Transform.rotate(
                angle: rotation,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.topCenter,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: PolaroidCard(
                        polaroid: widget.polaroid,
                        grayscaleOpacity: grayscale,
                      ),
                    ),
                    const Positioned(
                      top: 0,
                      child: Thumbtack(),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
