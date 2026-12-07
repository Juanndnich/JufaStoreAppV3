import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyProfileName = 'profile_name';
  static const String _keyOnboardingDone = 'onboarding_done';
  static const String _keySellRate = 'sell_rate';
  static const String _keyGamepassTax = 'gamepass_tax_enabled';
  static const String _keyPinLock = 'pin_lock_enabled';
  static const String _keyWebIntegration = 'web_integration_enabled';
  static const String _keyApiEndpoint = 'web_api_endpoint';
  static const String _keyAutoSync = 'auto_sync_enabled';
  static const String _keyWifiOnlySync = 'wifi_only_sync';
  static const String _keyLastBackup = 'last_backup_iso';
  static const String _keyUpdateNotif = 'update_notif_enabled';
  static const String _keyLastNotifiedVer = 'last_notified_version';
  static const String _keyWebOrderNotif = 'web_order_notif_enabled';
  static const String _keyAutoDeductWeb = 'auto_deduct_web_stock';
  static const String _keySyncStockWeb = 'sync_stock_to_web';
  static const String _keyStoreName = 'store_name';
  static const String _keyAdminWhatsapp = 'admin_whatsapp';
  static const String _keyProfileBio = 'profile_bio';
  static const String _keyAvatarPhotoPath = 'profile_avatar_path';
  static const String _keyBannerPath = 'banner_media_path';
  static const String _keyBannerGlobal = 'banner_global_enabled';
  static const String _keyBannerOverlay = 'banner_overlay_opacity';
  static const String _keyThemeMode = 'theme_mode'; // 'system'|'dark'|'light'
  static const String _keyAccentHex1 = 'accent_hex_1';
  static const String _keyAccentHex2 = 'accent_hex_2';
  static const String _keyGradientEnabled = 'theme_gradient_enabled';
  static const String _keyLastReminderDate = 'last_reminder_check_date';
  static const String _keyLowStockThreshold = 'low_stock_threshold';
  static const String _keyBiometricEnabled = 'biometric_unlock_enabled';

  // Clean Start defaults: 0 / empty / false where appropriate
  String get profileName => _prefs.getString(_keyProfileName) ?? '';
  Future<void> setProfileName(String value) =>
      _prefs.setString(_keyProfileName, value.trim());

  bool get isOnboardingDone => _prefs.getBool(_keyOnboardingDone) ?? false;
  Future<void> setOnboardingDone(bool value) =>
      _prefs.setBool(_keyOnboardingDone, value);

  /// Default 0 (empty — user sets their own selling rate)
  double get sellRate => _prefs.getDouble(_keySellRate) ?? 0;
  Future<void> setSellRate(double value) =>
      _prefs.setDouble(_keySellRate, value);

  bool get isGamepassTaxEnabled => _prefs.getBool(_keyGamepassTax) ?? false;
  Future<void> setGamepassTaxEnabled(bool value) =>
      _prefs.setBool(_keyGamepassTax, value);

  bool get isPinLockEnabled => _prefs.getBool(_keyPinLock) ?? true;
  Future<void> setPinLockEnabled(bool value) =>
      _prefs.setBool(_keyPinLock, value);

  bool get isWebIntegrationEnabled =>
      _prefs.getBool(_keyWebIntegration) ?? false;
  Future<void> setWebIntegrationEnabled(bool value) =>
      _prefs.setBool(_keyWebIntegration, value);

  String get apiEndpoint => _prefs.getString(_keyApiEndpoint) ?? '';
  Future<void> setApiEndpoint(String value) =>
      _prefs.setString(_keyApiEndpoint, value.trim());

  bool get isAutoSyncEnabled => _prefs.getBool(_keyAutoSync) ?? false;
  Future<void> setAutoSyncEnabled(bool value) =>
      _prefs.setBool(_keyAutoSync, value);

  bool get isWifiOnlySync => _prefs.getBool(_keyWifiOnlySync) ?? false;
  Future<void> setWifiOnlySync(bool value) =>
      _prefs.setBool(_keyWifiOnlySync, value);

  String get lastBackupIso => _prefs.getString(_keyLastBackup) ?? '';
  Future<void> setLastBackupIso(String value) =>
      _prefs.setString(_keyLastBackup, value);

  bool get isUpdateNotifEnabled => _prefs.getBool(_keyUpdateNotif) ?? true;
  Future<void> setUpdateNotifEnabled(bool value) =>
      _prefs.setBool(_keyUpdateNotif, value);

  String get lastNotifiedVersion => _prefs.getString(_keyLastNotifiedVer) ?? '';
  Future<void> setLastNotifiedVersion(String value) =>
      _prefs.setString(_keyLastNotifiedVer, value);

  bool get isWebOrderNotifEnabled => _prefs.getBool(_keyWebOrderNotif) ?? true;
  Future<void> setWebOrderNotifEnabled(bool value) =>
      _prefs.setBool(_keyWebOrderNotif, value);

  bool get isAutoDeductWebStock => _prefs.getBool(_keyAutoDeductWeb) ?? true;
  Future<void> setAutoDeductWebStock(bool value) =>
      _prefs.setBool(_keyAutoDeductWeb, value);

  bool get isSyncStockToWeb => _prefs.getBool(_keySyncStockWeb) ?? true;
  Future<void> setSyncStockToWeb(bool value) =>
      _prefs.setBool(_keySyncStockWeb, value);

  // Profile details
  String get storeName => _prefs.getString(_keyStoreName) ?? 'Jufa Store';
  Future<void> setStoreName(String value) =>
      _prefs.setString(_keyStoreName, value.trim());

  String get adminWhatsapp => _prefs.getString(_keyAdminWhatsapp) ?? '';
  Future<void> setAdminWhatsapp(String value) =>
      _prefs.setString(_keyAdminWhatsapp, value.trim());

  String get profileBio => _prefs.getString(_keyProfileBio) ?? '';
  Future<void> setProfileBio(String value) =>
      _prefs.setString(_keyProfileBio, value.trim());

  String get avatarPhotoPath => _prefs.getString(_keyAvatarPhotoPath) ?? '';
  Future<void> setAvatarPhotoPath(String value) =>
      _prefs.setString(_keyAvatarPhotoPath, value);

  // Global Seamless Banner (MP4 / GIF / IMG)
  String get bannerMediaPath => _prefs.getString(_keyBannerPath) ?? '';
  Future<void> setBannerMediaPath(String value) =>
      _prefs.setString(_keyBannerPath, value);

  bool get isBannerGlobalEnabled => _prefs.getBool(_keyBannerGlobal) ?? true;
  Future<void> setBannerGlobalEnabled(bool value) =>
      _prefs.setBool(_keyBannerGlobal, value);

  double get bannerOverlayOpacity =>
      _prefs.getDouble(_keyBannerOverlay) ?? 0.65;
  Future<void> setBannerOverlayOpacity(double value) =>
      _prefs.setDouble(_keyBannerOverlay, value);

  // Adaptive Theme & Custom HEX Gradient
  String get themeModeKey => _prefs.getString(_keyThemeMode) ?? 'dark';
  Future<void> setThemeModeKey(String value) =>
      _prefs.setString(_keyThemeMode, value);

  String get accentHex1 => _prefs.getString(_keyAccentHex1) ?? '#B4F053';
  Future<void> setAccentHex1(String value) =>
      _prefs.setString(_keyAccentHex1, value.trim().toUpperCase());

  String get accentHex2 => _prefs.getString(_keyAccentHex2) ?? '#38BDF8';
  Future<void> setAccentHex2(String value) =>
      _prefs.setString(_keyAccentHex2, value.trim().toUpperCase());

  bool get isGradientEnabled => _prefs.getBool(_keyGradientEnabled) ?? false;
  Future<void> setGradientEnabled(bool value) =>
      _prefs.setBool(_keyGradientEnabled, value);

  String get lastReminderCheckDate =>
      _prefs.getString(_keyLastReminderDate) ?? '';
  Future<void> setLastReminderCheckDate(String value) =>
      _prefs.setString(_keyLastReminderDate, value);

  int get lowStockThreshold => _prefs.getInt(_keyLowStockThreshold) ?? 1000;
  Future<void> setLowStockThreshold(int value) =>
      _prefs.setInt(_keyLowStockThreshold, value);

  bool get isBiometricEnabled => _prefs.getBool(_keyBiometricEnabled) ?? false;
  Future<void> setBiometricEnabled(bool value) =>
      _prefs.setBool(_keyBiometricEnabled, value);
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  return PreferencesService(ref.watch(sharedPreferencesProvider));
});
