import 'package:material_ui/material_ui.dart';

class AppColors {
  const AppColors._();

  // Base Matte Dark Palette
  static const Color bgPrimary = Color(0xFF121316);
  static const Color bgCard = Color(0xFF1B1D22);
  static const Color bgInput = Color(0xFF14161A);
  static const Color borderSubtle = Color(0xFF2E323A);

  // Primary Soft Lime Accent
  static const Color accentLime = Color(0xFFB4F053);
  static const Color accentGlow = Color(0xFFA3E635);
  static const Color textOnLime = Color(0xFF111316);

  // Typography Neutrals
  static const Color textPrimary = Color(0xFFF3F4F6);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textMuted = Color(0xFF6B7280);

  // Semantic Status Colors
  static const Color success = accentLime;
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningText = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerText = Color(0xFFF87171);
  static const Color info = Color(0xFF38BDF8);
  static const Color infoText = Color(0xFF7DD3FC);

  // Tints using .withValues (zero deprecated .withOpacity)
  static Color get badgeLimeBg => accentLime.withValues(alpha: 0.14);
  static Color get limeBorder => accentLime.withValues(alpha: 0.35);
  static Color get warningBg => warning.withValues(alpha: 0.12);
  static Color get warningBorder => warning.withValues(alpha: 0.45);
  static Color get dangerBg => danger.withValues(alpha: 0.10);
  static Color get dangerBorder => danger.withValues(alpha: 0.40);
  static Color get infoBg => info.withValues(alpha: 0.12);
  static Color get neutralBadgeBg => textPrimary.withValues(alpha: 0.07);
}
