import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_typography.dart';
import '../theme/theme_controller.dart';
import '../utils/ui_feedback.dart';

class PrimaryLimeButton extends ConsumerStatefulWidget {
  const PrimaryLimeButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 48,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;
  final bool isLoading;

  @override
  ConsumerState<PrimaryLimeButton> createState() => _PrimaryLimeButtonState();
}

class _PrimaryLimeButtonState extends ConsumerState<PrimaryLimeButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;
    final appearance = ref.watch(appAppearanceProvider);

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp:
          enabled
              ? (_) {
                setState(() => _pressed = false);
                UiFeedback.click();
                widget.onPressed?.call();
              }
              : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: AppMotion.microPress,
        curve: AppMotion.smoothCurve,
        child: AnimatedOpacity(
          opacity: enabled ? 1.0 : 0.45,
          duration: AppMotion.microPress,
          child: Container(
            height: widget.height,
            width: double.infinity,
            decoration: BoxDecoration(
              color:
                  appearance.gradientEnabled ? null : appearance.accentColor1,
              gradient:
                  appearance.gradientEnabled ? appearance.activeGradient : null,
              borderRadius: BorderRadius.circular(widget.height / 2),
            ),
            alignment: Alignment.center,
            child:
                widget.isLoading
                    ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: AppColors.textOnLime,
                      ),
                    )
                    : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.label,
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textOnLime,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (widget.icon != null) ...[
                          const SizedBox(width: 8),
                          Icon(
                            widget.icon,
                            size: 16,
                            color: AppColors.textOnLime,
                          ),
                        ],
                      ],
                    ),
          ),
        ),
      ),
    );
  }
}
