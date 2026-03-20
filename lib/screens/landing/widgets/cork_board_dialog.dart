import 'dart:math';

import 'package:flutter/material.dart';
import '../../../models/keyword.dart';
import '../../../models/polaroid.dart';
import 'polaroid_card.dart';

class CorkBoardDialog extends StatefulWidget {
  final Keyword keyword;

  const CorkBoardDialog({super.key, required this.keyword});

  @override
  State<CorkBoardDialog> createState() => _CorkBoardDialogState();
}

class _CorkBoardDialogState extends State<CorkBoardDialog> {
  final _overlayEntries = <OverlayEntry>[];

  @override
  void dispose() {
    for (final e in _overlayEntries) {
      e.remove();
    }
    super.dispose();
  }

  void _expandPolaroid(Polaroid polaroid) {
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ExpandedPolaroidOverlay(
        polaroid: polaroid,
        onDismiss: () {
          entry.remove();
          _overlayEntries.remove(entry);
        },
      ),
    );
    _overlayEntries.add(entry);
    Overlay.of(context, rootOverlay: true).insert(entry);
  }

  // 3개씩 나누어 Column+Row 그리드
  Widget _buildGrid(List<Polaroid> sorted) {
    final rows = <List<Polaroid>>[];
    for (int i = 0; i < sorted.length; i += 3) {
      rows.add(sorted.sublist(i, min(i + 3, sorted.length)));
    }

    return Column(
      children: rows.asMap().entries.map((rowEntry) {
        final rowIndex = rowEntry.key;
        final rowItems = rowEntry.value;
        final startIdx = rowIndex * 3;

        return Padding(
          padding: const EdgeInsets.only(bottom: 28),
          child: Row(
            mainAxisAlignment: rowItems.length == 3
                ? MainAxisAlignment.spaceAround
                : MainAxisAlignment.center,
            children: rowItems.asMap().entries.map((itemEntry) {
              final globalIndex = startIdx + itemEntry.key;
              final p = itemEntry.value;
              return Padding(
                padding: rowItems.length < 3
                    ? const EdgeInsets.symmetric(horizontal: 20)
                    : EdgeInsets.zero,
                child: PinnedPolaroid(
                  key: ValueKey(p.id),
                  polaroid: p,
                  index: globalIndex,
                  onTap: () => _expandPolaroid(p),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sorted = [...widget.keyword.polaroids]
      ..sort((a, b) => a.order.compareTo(b.order));

    return LayoutBuilder(
      builder: (context, constraints) {
        final boardWidth = (constraints.maxWidth - 48).clamp(320.0, 860.0);
        final boardHeight = (constraints.maxHeight - 80).clamp(320.0, 620.0);

        return Center(
          child: Container(
            width: boardWidth,
            height: boardHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              image: const DecorationImage(
                image: AssetImage('assets/image/cork.png'),
                fit: BoxFit.cover,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.6),
                  blurRadius: 50,
                  offset: const Offset(0, 20),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                children: [
                  // 미세 오버레이
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.black.withValues(alpha: 0.08),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.12),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 키워드 제목 핀
                  Positioned(
                    top: 16,
                    left: 24,
                    child: Row(
                      children: [
                        const Thumbtack(),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Text(
                            widget.keyword.text.toUpperCase(),
                            style: const TextStyle(
                              fontFamily: 'serif',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 2,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 닫기 버튼
                  Positioned(
                    top: 12,
                    right: 12,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  // 폴라로이드 3열 그리드
                  Positioned(
                    top: 60,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                      child: _buildGrid(sorted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── 확대 폴라로이드 오버레이 (Overlay 위에 렌더링) ───────────────────────────

class _ExpandedPolaroidOverlay extends StatefulWidget {
  final Polaroid polaroid;
  final VoidCallback onDismiss;

  const _ExpandedPolaroidOverlay({
    required this.polaroid,
    required this.onDismiss,
  });

  @override
  State<_ExpandedPolaroidOverlay> createState() =>
      _ExpandedPolaroidOverlayState();
}

class _ExpandedPolaroidOverlayState extends State<_ExpandedPolaroidOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _dismiss() async {
    await _ctrl.reverse();
    widget.onDismiss();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _dismiss,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, child) => ColoredBox(
          color: Colors.black.withValues(alpha: 0.75 * _ctrl.value),
          child: Center(
            child: Transform.scale(
              scale: Curves.easeOutBack.transform(_ctrl.value.clamp(0.0, 1.0)),
              child: child,
            ),
          ),
        ),
        child: GestureDetector(
          onTap: () {}, // 카드 클릭은 닫기 방지
          child: PolaroidCard(polaroid: widget.polaroid, expanded: true),
        ),
      ),
    );
  }
}
