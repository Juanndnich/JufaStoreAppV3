import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/preferences_service.dart';
import '../../../core/services/secure_storage_service.dart';
import '../../../core/utils/pin_hasher.dart';

class AuthRepository {
  AuthRepository(this._prefs, this._secureStorage);

  final PreferencesService _prefs;
  final SecureStorageService _secureStorage;

  bool get isOnboardingDone => _prefs.isOnboardingDone;
  bool get isPinLockEnabled => _prefs.isPinLockEnabled;
  String get profileName => _prefs.profileName;

  Future<void> completeOnboarding({
    required String profileName,
    required String pin,
  }) async {
    await _prefs.setProfileName(profileName);
    await _secureStorage.savePinHash(PinHasher.hash(pin));
    await _prefs.setPinLockEnabled(true);
    await _prefs.setOnboardingDone(true);
  }

  Future<bool> verifyPin(String pin) async {
    final stored = await _secureStorage.getPinHash();
    if (stored == null || stored.isEmpty) return false;
    final ok = PinHasher.verify(pin, stored);
    if (ok && PinHasher.isLegacyHash(stored)) {
      await _secureStorage.savePinHash(PinHasher.hash(pin));
    }
    return ok;
  }

  Future<void> updatePin(String newPin) async {
    await _secureStorage.savePinHash(PinHasher.hash(newPin));
  }

  Future<void> updateProfileName(String name) async {
    await _prefs.setProfileName(name);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(preferencesServiceProvider),
    ref.watch(secureStorageServiceProvider),
  );
});
