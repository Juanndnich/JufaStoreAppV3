import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme_ext.dart';
import '../theme/app_typography.dart';
import '../utils/ui_feedback.dart';

enum AlertTone { success, warning, danger, info }

class DarkAlertDialog {
  const DarkAlertDialog._();

  static Future<void> showMessage(
    BuildContext context, {
    required String title,
    required String message,
    AlertTone tone = AlertTone.success,
    String buttonLabel = 'Oke, Mengerti',
  }) async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Tutup dialog',
      barrierColor: Colors.black.withValues(alpha: 0.65),
      transitionDuration: AppMotion.dialog,
      pageBuilder:
          (ctx, _, __) => _AlertDialogBody(
            title: title,
            message: message,
            tone: tone,
            confirmLabel: buttonLabel,
          ),
      transitionBuilder: (ctx, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppMotion.bounceCurve,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: AppMotion.smoothCurve,
          ),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.90, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  static Future<bool> showConfirm(
    BuildContext context, {
    required String title,
    required String message,
    AlertTone tone = AlertTone.warning,
    String confirmLabel = 'Ya, Lanjutkan',
    String cancelLabel = 'Batal',
  }) async {
    final result = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Tutup dialog',
      barrierColor: Colors.black.withValues(alpha: 0.65),
      transitionDuration: AppMotion.dialog,
      pageBuilder:
          (ctx, _, __) => _AlertDialogBody(
            title: title,
            message: message,
            tone: tone,
            confirmLabel: confirmLabel,
            cancelLabel: cancelLabel,
          ),
      transitionBuilder: (ctx, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppMotion.bounceCurve,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: AppMotion.smoothCurve,
          ),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.90, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
    return result ?? false;
  }
}

class _AlertDialogBody extends StatelessWidget {
  const _AlertDialogBody({
    required this.title,
    required this.message,
    required this.tone,
    required this.confirmLabel,
    this.cancelLabel,
  });

  final String title;
  final String message;
  final AlertTone tone;
  final String confirmLabel;
  final String? cancelLabel;

  @override
  Widget build(BuildContext context) {
    final (icon, accent, bgTint, borderColor) = switch (tone) {
      AlertTone.success => (
        LucideIcons.check,
        context.accentText,
        context.accentBg,
        context.accentBorder,
      ),
      AlertTone.warning => (
        LucideIcons.circleAlert,
        AppColors.warningText,
        AppColors.warningBg,
        AppColors.warningBorder,
      ),
      AlertTone.danger => (
        LucideIcons.trash2,
        AppColors.dangerText,
        AppColors.dangerBg,
        AppColors.dangerBorder,
      ),
      AlertTone.info => (
        LucideIcons.info,
        AppColors.infoText,
        AppColors.infoBg,
        AppColors.info.withValues(alpha: 0.4),
      ),
    };

    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final cardBg = isLight ? theme.colorScheme.surface : AppColors.bgCard;
    final cancelBg = isLight ? const Color(0xFFEEF1F6) : AppColors.bgInput;
    final cancelBorder =
        isLight ? theme.colorScheme.outline : AppColors.borderSubtle;

    final confirmBg =
        tone == AlertTone.danger
            ? AppColors.danger
            : theme.colorScheme.primary;
    final confirmFg =
        tone == AlertTone.danger
            ? Colors.white
            : confirmBg.computeLuminance() > 0.45
            ? AppColors.textOnLime
            : Colors.white;

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: MediaQuery.sizeOf(context).width - 40,
          constraints: const BoxConstraints(maxWidth: 360),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: bgTint,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: accent, size: 22),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.cardHeading.copyWith(fontSize: 15),
              ),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.label.copyWith(fontSize: 11.5),
              ),
              const SizedBox(height: 18),
              if (cancelLabel == null)
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: confirmBg,
                      foregroundColor: confirmFg,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    onPressed: () {
                      UiFeedback.click();
                      Navigator.of(context).pop(true);
                    },
                    child: Text(
                      confirmLabel,
                      style: AppTypography.bodyMedium.copyWith(
                        color: confirmFg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 42,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: cancelBg,
                            foregroundColor: AppColors.textSecondary,
                            side: BorderSide(color: cancelBorder),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(21),
                            ),
                          ),
                          onPressed: () {
                            UiFeedback.softClick();
                            Navigator.of(context).pop(false);
                          },
                          child: Text(
                            cancelLabel!,
                            style: AppTypography.label.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 42,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: confirmBg,
                            foregroundColor: confirmFg,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(21),
                            ),
                          ),
                          onPressed: () {
                            UiFeedback.heavyClick();
                            Navigator.of(context).pop(true);
                          },
                          child: Text(
                            confirmLabel,
                            style: AppTypography.label.copyWith(
                              color: confirmFg,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
