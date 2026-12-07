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
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final accent = theme.colorScheme.primary;
    final (bg, fg) = switch (tone) {
      MicroBadgeTone.lime => (
        accent.withValues(alpha: isLight ? 0.18 : 0.14),
        isLight && accent.computeLuminance() > 0.65
            ? const Color(0xFF3F6212)
            : accent,
      ),
      MicroBadgeTone.warning => (
        AppColors.warningBg,
        isLight ? const Color(0xFFB45309) : AppColors.warningText,
      ),
      MicroBadgeTone.danger => (
        AppColors.dangerBg,
        isLight ? const Color(0xFFB91C1C) : AppColors.dangerText,
      ),
      MicroBadgeTone.info => (
        AppColors.infoBg,
        isLight ? const Color(0xFF0369A1) : AppColors.infoText,
      ),
      MicroBadgeTone.neutral => (
        isLight
            ? theme.colorScheme.onSurface.withValues(alpha: 0.07)
            : AppColors.neutralBadgeBg,
        isLight ? const Color(0xFF4B5563) : AppColors.textSecondary,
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
