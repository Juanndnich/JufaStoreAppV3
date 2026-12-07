import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

class JufaAccentTheme extends ThemeExtension<JufaAccentTheme> {
  const JufaAccentTheme({
    required this.accent1,
    required this.accent2,
    required this.gradientEnabled,
  });

  final Color accent1;
  final Color accent2;
  final bool gradientEnabled;

  LinearGradient get gradient => LinearGradient(
    colors: [accent1, accent2],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  @override
  JufaAccentTheme copyWith({
    Color? accent1,
    Color? accent2,
    bool? gradientEnabled,
  }) {
    return JufaAccentTheme(
      accent1: accent1 ?? this.accent1,
      accent2: accent2 ?? this.accent2,
      gradientEnabled: gradientEnabled ?? this.gradientEnabled,
    );
  }

  @override
  JufaAccentTheme lerp(ThemeExtension<JufaAccentTheme>? other, double t) {
    if (other is! JufaAccentTheme) return this;
    return JufaAccentTheme(
      accent1: Color.lerp(accent1, other.accent1, t) ?? accent1,
      accent2: Color.lerp(accent2, other.accent2, t) ?? accent2,
      gradientEnabled: t < 0.5 ? gradientEnabled : other.gradientEnabled,
    );
  }
}

extension AppThemeX on BuildContext {
  JufaAccentTheme get _jufa =>
      Theme.of(this).extension<JufaAccentTheme>() ??
      const JufaAccentTheme(
        accent1: AppColors.accentLime,
        accent2: AppColors.info,
        gradientEnabled: false,
      );

  bool get isLightMode => Theme.of(this).brightness == Brightness.light;

  Color get accent => _jufa.accent1;
  Color get accent2 => _jufa.accent2;
  bool get isGradientTheme => _jufa.gradientEnabled;
  LinearGradient get accentGradient => _jufa.gradient;

  /// Foreground color (dark or white) for text/icons placed ON TOP of accent fill.
  Color get onAccent {
    final avgLum =
        isGradientTheme
            ? (accent.computeLuminance() + accent2.computeLuminance()) / 2
            : accent.computeLuminance();
    return avgLum > 0.45 ? AppColors.textOnLime : Colors.white;
  }

  /// Legible accent color for text & icons on surface backgrounds (darkened in Light Mode if too bright).
  Color get accentText {
    if (!isLightMode) return accent;
    if (accent.computeLuminance() <= 0.45) return accent;
    final hsl = HSLColor.fromColor(accent);
    return hsl.withLightness((hsl.lightness * 0.56).clamp(0.22, 0.38)).toColor();
  }

  Color get accentBg => accent.withValues(alpha: isLightMode ? 0.16 : 0.14);
  Color get accentBorder => accent.withValues(alpha: isLightMode ? 0.45 : 0.35);

  Color get surfaceCard =>
      isLightMode ? Theme.of(this).colorScheme.surface : AppColors.bgCard;
  Color get surfaceInput =>
      isLightMode ? const Color(0xFFEEF1F6) : AppColors.bgInput;
  Color get subtleBorder =>
      isLightMode ? const Color(0xFFDCE1EA) : AppColors.borderSubtle;
  Color get textPrimary => Theme.of(this).colorScheme.onSurface;
  Color get textSecondary =>
      isLightMode ? const Color(0xFF4B5563) : AppColors.textSecondary;

  BoxDecoration accentFillDecoration({double borderRadius = 16}) {
    return BoxDecoration(
      color: isGradientTheme ? null : accent,
      gradient: isGradientTheme ? accentGradient : null,
      borderRadius: BorderRadius.circular(borderRadius),
    );
  }
}
