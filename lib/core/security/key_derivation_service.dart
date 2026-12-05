import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';
import 'package:personal_vault/core/security/crypto_service.dart';

/// Argon2id key derivation and HKDF for the vault key hierarchy.
class KeyDerivationService {
  /// Derive KEK_P from [password] using Argon2id.
  static Future<Uint8List> deriveKekFromPassword({
    required String password,
    required Uint8List salt,
    int memory = 65536,
    int iterations = 3,
    int parallelism = 1,
    int hashLength = 32,
  }) async {
    final algorithm = Argon2id(
      memory: memory,
      iterations: iterations,
      parallelism: parallelism,
      hashLength: hashLength,
    );
    final secretKey = await algorithm.deriveKey(
      secretKey: SecretKey(Uint8List.fromList(password.codeUnits)),
      nonce: salt,
    );
    final bytes = await secretKey.extractBytes();
    return Uint8List.fromList(bytes);
  }

  /// Derive KEK_R from the recovery key using HKDF-SHA256.
  static Future<Uint8List> deriveKekFromRecoveryKey({
    required Uint8List recoveryKey,
  }) async {
    return CryptoService.hkdfDerive(
      input: recoveryKey,
      info: 'personal-vault-recovery-kek',
    );
  }

  /// Derive the SQLCipher database key from the DEK.
  static Future<Uint8List> deriveDatabaseKey({
    required Uint8List dek,
  }) async {
    return CryptoService.hkdfDerive(
      input: dek,
      info: 'vault-db',
    );
  }

  /// Derive the field-level encryption key from the DEK.
  static Future<Uint8List> deriveFieldKey({
    required Uint8List dek,
  }) async {
    return CryptoService.hkdfDerive(
      input: dek,
      info: 'vault-field',
    );
  }
}
