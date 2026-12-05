import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  SecureStorageService(this._storage);

  final FlutterSecureStorage _storage;

  static const String _keyPinHash = 'jufa_pin_hash';
  static const String _keyPairingCode = 'jufa_pairing_code';

  Future<String?> getPinHash() => _storage.read(key: _keyPinHash);

  Future<void> savePinHash(String hash) =>
      _storage.write(key: _keyPinHash, value: hash);

  Future<void> clearPinHash() => _storage.delete(key: _keyPinHash);

  Future<String?> getPairingCode() => _storage.read(key: _keyPairingCode);

  Future<void> savePairingCode(String code) =>
      _storage.write(key: _keyPairingCode, value: code);

  Future<void> clearPairingCode() => _storage.delete(key: _keyPairingCode);
}

final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  const storage = FlutterSecureStorage();
  return SecureStorageService(storage);
});
