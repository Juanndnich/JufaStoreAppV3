import 'dart:convert';
import 'package:crypto/crypto.dart';

class PinHasher {
  const PinHasher._();

  static const String _salt = 'jufa_store_pin_v3_salt';

  static String hash(String pin) {
    final bytes = utf8.encode('$_salt:$pin');
    return sha256.convert(bytes).toString();
  }

  static bool verify(String pin, String storedHash) {
    return hash(pin) == storedHash;
  }
}
