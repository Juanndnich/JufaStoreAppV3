import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../services/preferences_service.dart';
import 'app_colors.dart';

Color? tryParseHexColor(String raw) {
  final cleaned = raw.trim().replaceFirst('#', '');
  if (cleaned.length != 6 && cleaned.length != 8) return null;
  final full = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
  final value = int.tryParse(full, radix: 16);
  if (value == null) return null;
  return Color(value);
}

class AppAppearanceState {
  const AppAppearanceState({
    required this.themeModeKey,
    required this.accentHex1,
    required this.accentHex2,
    required this.gradientEnabled,
    required this.avatarPath,
    required this.bannerPath,
    required this.bannerGlobalEnabled,
    required this.bannerOverlayOpacity,
  });

  final String themeModeKey; // 'system', 'dark', 'light'
  final String accentHex1;
  final String accentHex2;
  final bool gradientEnabled;
  final String avatarPath;
  final String bannerPath;
  final bool bannerGlobalEnabled;
  final double bannerOverlayOpacity;

  ThemeMode get themeMode => switch (themeModeKey) {
    'system' => ThemeMode.system,
    'light' => ThemeMode.light,
    _ => ThemeMode.dark,
  };

  Color get accentColor1 =>
      tryParseHexColor(accentHex1) ?? AppColors.accentLime;

  Color get accentColor2 => tryParseHexColor(accentHex2) ?? AppColors.info;

  LinearGradient get activeGradient => LinearGradient(
    colors: [accentColor1, accentColor2],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  bool get hasAvatarPhoto => avatarPath.trim().isNotEmpty;

  bool get hasBannerFile => bannerPath.trim().isNotEmpty;

  AppAppearanceState copyWith({
    String? themeModeKey,
    String? accentHex1,
    String? accentHex2,
    bool? gradientEnabled,
    String? avatarPath,
    String? bannerPath,
    bool? bannerGlobalEnabled,
    double? bannerOverlayOpacity,
  }) {
    return AppAppearanceState(
      themeModeKey: themeModeKey ?? this.themeModeKey,
      accentHex1: accentHex1 ?? this.accentHex1,
      accentHex2: accentHex2 ?? this.accentHex2,
      gradientEnabled: gradientEnabled ?? this.gradientEnabled,
      avatarPath: avatarPath ?? this.avatarPath,
      bannerPath: bannerPath ?? this.bannerPath,
      bannerGlobalEnabled: bannerGlobalEnabled ?? this.bannerGlobalEnabled,
      bannerOverlayOpacity: bannerOverlayOpacity ?? this.bannerOverlayOpacity,
    );
  }
}

class AppAppearanceController extends StateNotifier<AppAppearanceState> {
  AppAppearanceController(this._prefs)
    : super(
        AppAppearanceState(
          themeModeKey: _prefs.themeModeKey,
          accentHex1: _prefs.accentHex1,
          accentHex2: _prefs.accentHex2,
          gradientEnabled: _prefs.isGradientEnabled,
          avatarPath: _prefs.avatarPhotoPath,
          bannerPath: _prefs.bannerMediaPath,
          bannerGlobalEnabled: _prefs.isBannerGlobalEnabled,
          bannerOverlayOpacity: _prefs.bannerOverlayOpacity,
        ),
      );

  final PreferencesService _prefs;

  Future<void> setThemeModeKey(String key) async {
    await _prefs.setThemeModeKey(key);
    state = state.copyWith(themeModeKey: key);
  }

  Future<void> setAccentHex1(String hex) async {
    final trimmed = hex.trim().toUpperCase();
    final normalized = trimmed.startsWith('#') ? trimmed : '#$trimmed';
    await _prefs.setAccentHex1(normalized);
    state = state.copyWith(accentHex1: normalized);
  }

  Future<void> setAccentHex2(String hex) async {
    final trimmed = hex.trim().toUpperCase();
    final normalized = trimmed.startsWith('#') ? trimmed : '#$trimmed';
    await _prefs.setAccentHex2(normalized);
    state = state.copyWith(accentHex2: normalized);
  }

  Future<void> setGradientEnabled(bool enabled) async {
    await _prefs.setGradientEnabled(enabled);
    state = state.copyWith(gradientEnabled: enabled);
  }

  Future<void> setAvatarPath(String path) async {
    await _prefs.setAvatarPhotoPath(path);
    state = state.copyWith(avatarPath: path);
  }

  Future<void> setBannerPath(String path) async {
    await _prefs.setBannerMediaPath(path);
    state = state.copyWith(bannerPath: path);
  }

  Future<void> setBannerGlobalEnabled(bool enabled) async {
    await _prefs.setBannerGlobalEnabled(enabled);
    state = state.copyWith(bannerGlobalEnabled: enabled);
  }

  Future<void> setBannerOverlayOpacity(double opacity) async {
    final clamped = opacity.clamp(0.2, 0.9);
    await _prefs.setBannerOverlayOpacity(clamped);
    state = state.copyWith(bannerOverlayOpacity: clamped);
  }
}

final appAppearanceProvider =
    StateNotifierProvider<AppAppearanceController, AppAppearanceState>((ref) {
      return AppAppearanceController(ref.watch(preferencesServiceProvider));
    });
