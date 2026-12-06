import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class BiometricService {
  static const _dekStorageKey = 'vault_biometric_dek';
  static final _auth = LocalAuthentication();
  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static Future<bool> isAvailable() async {
    if (kIsWeb) return false;
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isDeviceSupported = await _auth.isDeviceSupported();
      return canCheck && isDeviceSupported;
    } on PlatformException {
      return false;
    }
  }

  static Future<List<BiometricType>> getAvailableBiometrics() async {
    if (kIsWeb) return [];
    try {
      return await _auth.getAvailableBiometrics();
    } on PlatformException {
      return [];
    }
  }

  static Future<bool> authenticate({String reason = 'Unlock your vault'}) async {
    if (kIsWeb) return false;
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } on PlatformException {
      return false;
    }
  }

  static Future<void> storeDekForBiometric(Uint8List dek) async {
    final encoded = dek.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await _secureStorage.write(key: _dekStorageKey, value: encoded);
  }

  static Future<Uint8List?> retrieveDekFromBiometric() async {
    final encoded = await _secureStorage.read(key: _dekStorageKey);
    if (encoded == null) return null;
    final bytes = <int>[];
    for (var i = 0; i < encoded.length; i += 2) {
      bytes.add(int.parse(encoded.substring(i, i + 2), radix: 16));
    }
    return Uint8List.fromList(bytes);
  }

  static Future<void> clearStoredDek() async {
    await _secureStorage.delete(key: _dekStorageKey);
  }

  static Future<bool> hasStoredDek() async {
    final value = await _secureStorage.read(key: _dekStorageKey);
    return value != null;
  }
}
