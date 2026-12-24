import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Conservation du jeton de renouvellement entre deux ouvertures.
/// Le jeton d'accès, lui, ne quitte jamais la mémoire.
abstract interface class TokenStore {
  Future<String?> read();

  Future<void> write(String refreshToken);

  Future<void> clear();
}

/// Trousseau iOS / Keystore Android.
class SecureTokenStore implements TokenStore {
  const SecureTokenStore([this._storage = const FlutterSecureStorage()]);

  static const String _key = 'jobely.refresh_token';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } on PlatformException {
      // Clé de chiffrement perdue (restauration d'appareil) : reconnexion.
      return null;
    }
  }

  @override
  Future<void> write(String refreshToken) =>
      _storage.write(key: _key, value: refreshToken);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
