import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_typography.dart';
import '../utils/ui_feedback.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    (LucideIcons.house, 'Home'),
    (LucideIcons.box, 'Stock'),
    (LucideIcons.calculator, 'Hitung'),
    (LucideIcons.circlePlus, 'Catat'),
    (LucideIcons.layoutGrid, 'Lainnya'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgPrimary,
        border: Border(
          top: BorderSide(color: AppColors.borderSubtle, width: 0.8),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: List.generate(_items.length, (idx) {
              final (icon, label) = _items[idx];
              final selected = idx == currentIndex;
              final color =
                  selected ? AppColors.accentLime : AppColors.textMuted;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    UiFeedback.softClick();
                    if (!selected) {
                      onTap(idx);
                    }
                  },
                  splashColor: AppColors.badgeLimeBg,
                  highlightColor: Colors.transparent,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: AppMotion.tabTransition,
                        curve: AppMotion.smoothCurve,
                        padding: EdgeInsets.symmetric(
                          horizontal: selected ? 14 : 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color:
                              selected
                                  ? AppColors.badgeLimeBg
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: AnimatedScale(
                          scale: selected ? 1.1 : 1.0,
                          duration: AppMotion.tabTransition,
                          curve: AppMotion.bounceCurve,
                          child: Icon(icon, size: 20, color: color),
                        ),
                      ),
                      const SizedBox(height: 3),
                      AnimatedDefaultTextStyle(
                        duration: AppMotion.tabTransition,
                        curve: AppMotion.smoothCurve,
                        style: AppTypography.micro.copyWith(
                          color: color,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w400,
                        ),
                        child: Text(label),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
