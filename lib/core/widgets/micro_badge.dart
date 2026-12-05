import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum MicroBadgeTone { lime, warning, danger, info, neutral }

class MicroBadge extends StatelessWidget {
  const MicroBadge({
    super.key,
    required this.label,
    this.tone = MicroBadgeTone.lime,
  });

  final String label;
  final MicroBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      MicroBadgeTone.lime => (AppColors.badgeLimeBg, AppColors.accentLime),
      MicroBadgeTone.warning => (AppColors.warningBg, AppColors.warningText),
      MicroBadgeTone.danger => (AppColors.dangerBg, AppColors.dangerText),
      MicroBadgeTone.info => (AppColors.infoBg, AppColors.infoText),
      MicroBadgeTone.neutral => (
        AppColors.neutralBadgeBg,
        AppColors.textSecondary,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: AppTypography.micro.copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
