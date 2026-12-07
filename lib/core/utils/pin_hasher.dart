import 'dart:convert';
import 'package:crypto/crypto.dart';

class PinHasher {
  const PinHasher._();

  static const String _legacySalt = 'jufa_store_pin_v3_salt';
  static const String _v2Prefix = 'v2:';
  static const int _iterations = 10000;

  static String hash(String pin) {
    final key = utf8.encode('$_legacySalt:hmac_v2');
    var digest = Hmac(sha256, key).convert(utf8.encode(pin)).bytes;
    for (var i = 1; i < _iterations; i++) {
      digest = Hmac(sha256, key).convert(digest).bytes;
    }
    final hex = digest.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '$_v2Prefix$hex';
  }

  static String _legacyHash(String pin) {
    final bytes = utf8.encode('$_legacySalt:$pin');
    return sha256.convert(bytes).toString();
  }

  static bool isLegacyHash(String storedHash) =>
      !storedHash.startsWith(_v2Prefix);

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  static bool verify(String pin, String storedHash) {
    if (storedHash.startsWith(_v2Prefix)) {
      return _constantTimeEquals(hash(pin), storedHash);
    }
    return _constantTimeEquals(_legacyHash(pin), storedHash);
  }
}
