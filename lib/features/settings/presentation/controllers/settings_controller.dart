import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/preferences_service.dart';

final webIntegrationEnabledProvider = StateProvider<bool>((ref) {
  return ref.watch(preferencesServiceProvider).isWebIntegrationEnabled;
});

final pinLockEnabledProvider = StateProvider<bool>((ref) {
  return ref.watch(preferencesServiceProvider).isPinLockEnabled;
});

final gamepassTaxEnabledProvider = StateProvider<bool>((ref) {
  return ref.watch(preferencesServiceProvider).isGamepassTaxEnabled;
});

final autoSyncEnabledProvider = StateProvider<bool>((ref) {
  return ref.watch(preferencesServiceProvider).isAutoSyncEnabled;
});

final wifiOnlySyncProvider = StateProvider<bool>((ref) {
  return ref.watch(preferencesServiceProvider).isWifiOnlySync;
});
