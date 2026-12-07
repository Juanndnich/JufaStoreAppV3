import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../utils/ui_feedback.dart';

class SurfaceCard extends StatefulWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.backgroundColor,
    this.borderRadius = 18,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? backgroundColor;
  final double borderRadius;
  final VoidCallback? onTap;

  @override
  State<SurfaceCard> createState() => _SurfaceCardState();
}

class _SurfaceCardState extends State<SurfaceCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final defaultBg = isLight ? theme.colorScheme.surface : AppColors.bgCard;
    final effectiveBorder =
        widget.borderColor ?? (isLight ? theme.colorScheme.outline : null);

    final card = AnimatedScale(
      scale: _pressed ? 0.975 : 1.0,
      duration: AppMotion.microPress,
      curve: AppMotion.smoothCurve,
      child: Container(
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.backgroundColor ?? defaultBg,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border:
              effectiveBorder != null
                  ? Border.all(color: effectiveBorder, width: 1)
                  : null,
        ),
        child: widget.child,
      ),
    );

    if (widget.onTap == null) return card;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        UiFeedback.click();
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: card,
    );
  }
}
