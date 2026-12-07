import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/ui_feedback.dart';

class PinDotsRow extends StatelessWidget {
  const PinDotsRow({
    super.key,
    required this.length,
    this.maxLength = 6,
    this.hasError = false,
  });

  final int length;
  final int maxLength;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(maxLength, (i) {
        final filled = i < length;
        final color =
            hasError
                ? AppColors.danger
                : filled
                ? context.accent
                : context.subtleBorder;
        return AnimatedContainer(
          duration: AppMotion.microPress,
          curve: AppMotion.defaultCurve,
          margin: const EdgeInsets.symmetric(horizontal: 7),
          width: filled ? 15 : 13,
          height: filled ? 15 : 13,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? color : Colors.transparent,
            border: Border.all(color: color, width: 1.6),
          ),
        );
      }),
    );
  }
}

class PinKeypadWidget extends StatelessWidget {
  const PinKeypadWidget({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    required this.onClearAll,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['AC', '0', 'DEL'],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children:
          rows.map((row) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children:
                    row.map((key) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: _KeypadButton(
                          label: key,
                          onTap: () {
                            UiFeedback.click();
                            if (key == 'AC') {
                              onClearAll();
                            } else if (key == 'DEL') {
                              onBackspace();
                            } else {
                              onDigit(key);
                            }
                          },
                        ),
                      );
                    }).toList(),
              ),
            );
          }).toList(),
    );
  }
}

class _KeypadButton extends StatefulWidget {
  const _KeypadButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_KeypadButton> createState() => _KeypadButtonState();
}

class _KeypadButtonState extends State<_KeypadButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isAc = widget.label == 'AC';
    final isDel = widget.label == 'DEL';

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: AppMotion.microPress,
        curve: AppMotion.defaultCurve,
        child: Container(
          width: 76,
          height: 58,
          decoration: BoxDecoration(
            color:
                isAc
                    ? AppColors.warningBg
                    : _pressed
                    ? context.subtleBorder
                    : context.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isAc ? AppColors.warningBorder : context.subtleBorder,
              width: 1,
            ),
          ),
          alignment: Alignment.center,
          child:
              isDel
                  ? Icon(
                    LucideIcons.delete,
                    color: context.textSecondary,
                    size: 20,
                  )
                  : Text(
                    widget.label,
                    style: AppTypography.pageTitle.copyWith(
                      fontSize: isAc ? 15 : 21,
                      color:
                          isAc ? AppColors.warningText : context.textPrimary,
                    ),
                  ),
        ),
      ),
    );
  }
}
