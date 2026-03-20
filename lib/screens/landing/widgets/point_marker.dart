import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_sizes.dart';
import '../../../constants/app_text_styles.dart';
import '../../../models/image_point.dart';
import '../../../utils/app_dialog.dart';

class PointMarker extends StatefulWidget {
  final ImagePoint point;
  final Size containerSize;

  const PointMarker({
    super.key,
    required this.point,
    required this.containerSize,
  });

  @override
  State<PointMarker> createState() => _PointMarkerState();
}

class _PointMarkerState extends State<PointMarker>
    with SingleTickerProviderStateMixin {
  bool _hovered = false;
  OverlayEntry? _tooltipEntry;
  late AnimationController _pulseController;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _removeTooltip();
    _pulseController.dispose();
    super.dispose();
  }

  void _showTooltip(BuildContext context) {
    if (widget.point.tooltipText.isEmpty) return;
    _removeTooltip();

    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final pos = box.localToGlobal(Offset.zero);

    _tooltipEntry = OverlayEntry(
      builder: (_) => Positioned(
        left: pos.dx - 80,
        top: pos.dy - 56,
        child: _TooltipCard(text: widget.point.tooltipText),
      ),
    );
    Overlay.of(context).insert(_tooltipEntry!);
  }

  void _removeTooltip() {
    _tooltipEntry?.remove();
    _tooltipEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.containerSize.width * widget.point.xPercent -
        AppSizes.pointSize / 2;
    final top = widget.containerSize.height * widget.point.yPercent -
        AppSizes.pointSize / 2;

    return Positioned(
      left: left,
      top: top,
      child: MouseRegion(
        onEnter: (_) {
          setState(() => _hovered = true);
          _showTooltip(context);
        },
        onExit: (_) {
          setState(() => _hovered = false);
          _removeTooltip();
        },
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () {
            _removeTooltip();
            if (widget.point.pages.isNotEmpty) {
              AppDialog.showBookPopup(context, widget.point.pages);
            }
          },
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (_, child) => Transform.scale(
              scale: _hovered ? 1.3 : _pulse.value,
              child: child,
            ),
          child: Container(
            width: AppSizes.pointSize,
            height: AppSizes.pointSize,
            decoration: BoxDecoration(
              color: _hovered ? AppColors.pointHover : AppColors.pointFill,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.pointBorder,
                width: AppSizes.pointBorderWidth,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: _hovered ? 0.6 : 0.3),
                  blurRadius: _hovered ? 12 : 6,
                  spreadRadius: _hovered ? 2 : 0,
                ),
              ],
            ),
          ),
          ),
        ),
      ),
    );
  }
}

class _TooltipCard extends StatelessWidget {
  final String text;
  const _TooltipCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md,
          vertical: AppSizes.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 8,
            ),
          ],
        ),
        child: Text(text, style: AppTextStyles.tooltip),
      ),
    );
  }
}
