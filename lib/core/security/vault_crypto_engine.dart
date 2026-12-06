import 'dart:convert';
import 'dart:typed_data';
import 'package:personal_vault/core/security/crypto_service.dart';
import 'package:personal_vault/core/security/key_derivation_service.dart';

/// High-level orchestration of vault cryptographic operations.
///
/// Coordinates key hierarchy: vault creation, unlock, password change, recovery.
class VaultCryptoEngine {
  Uint8List? _dek;
  Uint8List? _fieldKey;
  Uint8List? _dbKey;
  String? _vaultId;

  bool get isUnlocked => _dek != null;
  String? get vaultId => _vaultId;

  /// Create a new vault: generate all keys and return the data to persist.
  Future<VaultCreationResult> createVault({
    required String vaultId,
    required String masterPassword,
    int argon2Memory = 65536,
    int argon2Iterations = 3,
    int argon2Parallelism = 1,
  }) async {
    final salt = CryptoService.randomBytes(16);
    final dek = CryptoService.randomBytes(32);
    final recoveryKey = CryptoService.randomBytes(32);

    final kekP = await KeyDerivationService.deriveKekFromPassword(
      password: masterPassword,
      salt: salt,
      memory: argon2Memory,
      iterations: argon2Iterations,
      parallelism: argon2Parallelism,
    );

    final kekR = await KeyDerivationService.deriveKekFromRecoveryKey(
      recoveryKey: recoveryKey,
    );

    final aadPassword = CryptoService.buildAad(
      vaultId: vaultId,
      purpose: 'dek-wrap-password',
    );
    final aadRecovery = CryptoService.buildAad(
      vaultId: vaultId,
      purpose: 'dek-wrap-recovery',
    );

    final passwordEnvelope = await CryptoService.wrapKey(
      dek: dek,
      kek: kekP,
      aad: aadPassword,
    );
    final recoveryEnvelope = await CryptoService.wrapKey(
      dek: dek,
      kek: kekR,
      aad: aadRecovery,
    );

    _dek = Uint8List.fromList(dek);
    _vaultId = vaultId;
    _fieldKey = await KeyDerivationService.deriveFieldKey(dek: _dek!);
    _dbKey = await KeyDerivationService.deriveDatabaseKey(dek: _dek!);

    return VaultCreationResult(
      salt: salt,
      recoveryKey: recoveryKey,
      passwordWrappedDek: passwordEnvelope.wrappedDek,
      passwordNonce: passwordEnvelope.nonce,
      recoveryWrappedDek: recoveryEnvelope.wrappedDek,
      recoveryNonce: recoveryEnvelope.nonce,
      dbKey: _dbKey!,
    );
  }

  /// Unlock the vault with the master password.
  Future<Uint8List> unlockWithPassword({
    required String vaultId,
    required String password,
    required Uint8List salt,
    required Uint8List wrappedDek,
    required Uint8List nonce,
    int argon2Memory = 65536,
    int argon2Iterations = 3,
    int argon2Parallelism = 1,
  }) async {
    final kek = await KeyDerivationService.deriveKekFromPassword(
      password: password,
      salt: salt,
      memory: argon2Memory,
      iterations: argon2Iterations,
      parallelism: argon2Parallelism,
    );

    final aad = CryptoService.buildAad(
      vaultId: vaultId,
      purpose: 'dek-wrap-password',
    );

    final dek = await CryptoService.unwrapKey(
      wrappedDek: wrappedDek,
      nonce: nonce,
      kek: kek,
      aad: aad,
    );

    _dek = dek;
    _vaultId = vaultId;
    _fieldKey = await KeyDerivationService.deriveFieldKey(dek: dek);
    _dbKey = await KeyDerivationService.deriveDatabaseKey(dek: dek);

    return _dbKey!;
  }

  /// Unlock the vault with the recovery key.
  Future<Uint8List> unlockWithRecoveryKey({
    required String vaultId,
    required Uint8List recoveryKey,
    required Uint8List wrappedDek,
    required Uint8List nonce,
  }) async {
    final kek = await KeyDerivationService.deriveKekFromRecoveryKey(
      recoveryKey: recoveryKey,
    );

    final aad = CryptoService.buildAad(
      vaultId: vaultId,
      purpose: 'dek-wrap-recovery',
    );

    final dek = await CryptoService.unwrapKey(
      wrappedDek: wrappedDek,
      nonce: nonce,
      kek: kek,
      aad: aad,
    );

    _dek = dek;
    _vaultId = vaultId;
    _fieldKey = await KeyDerivationService.deriveFieldKey(dek: dek);
    _dbKey = await KeyDerivationService.deriveDatabaseKey(dek: dek);

    return _dbKey!;
  }

  /// Re-wrap the DEK after a password change.
  Future<({Uint8List wrappedDek, Uint8List nonce, Uint8List newSalt})>
      changePassword({
    required String newPassword,
    int argon2Memory = 65536,
    int argon2Iterations = 3,
    int argon2Parallelism = 1,
  }) async {
    if (_dek == null || _vaultId == null) {
      throw StateError('Vault must be unlocked before changing password');
    }

    final newSalt = CryptoService.randomBytes(16);
    final newKek = await KeyDerivationService.deriveKekFromPassword(
      password: newPassword,
      salt: newSalt,
      memory: argon2Memory,
      iterations: argon2Iterations,
      parallelism: argon2Parallelism,
    );

    final aad = CryptoService.buildAad(
      vaultId: _vaultId!,
      purpose: 'dek-wrap-password',
    );

    final envelope = await CryptoService.wrapKey(
      dek: _dek!,
      kek: newKek,
      aad: aad,
    );

    return (
      wrappedDek: envelope.wrappedDek,
      nonce: envelope.nonce,
      newSalt: newSalt,
    );
  }

  /// Encrypt a field value using the derived field key.
  Future<Uint8List> encryptField(String plaintext) async {
    if (_fieldKey == null || _vaultId == null) {
      throw StateError('Vault must be unlocked');
    }
    final aad = CryptoService.buildAad(
      vaultId: _vaultId!,
      purpose: 'field-encrypt',
    );
    return CryptoService.encrypt(
      plaintext: Uint8List.fromList(utf8.encode(plaintext)),
      key: _fieldKey!,
      aad: aad,
    );
  }

  /// Decrypt a field value.
  Future<String> decryptField(Uint8List cipherBlob) async {
    if (_fieldKey == null || _vaultId == null) {
      throw StateError('Vault must be unlocked');
    }
    final aad = CryptoService.buildAad(
      vaultId: _vaultId!,
      purpose: 'field-encrypt',
    );
    final plaintext = await CryptoService.decrypt(
      cipherBlob: cipherBlob,
      key: _fieldKey!,
      aad: aad,
    );
    return utf8.decode(plaintext);
  }

  /// Get the DEK for biometric storage (must be unlocked).
  Uint8List? get dek => _dek != null ? Uint8List.fromList(_dek!) : null;

  /// Restore session from a previously stored DEK (biometric unlock).
  Future<Uint8List> restoreFromDek({
    required String vaultId,
    required Uint8List dek,
  }) async {
    _dek = Uint8List.fromList(dek);
    _vaultId = vaultId;
    _fieldKey = await KeyDerivationService.deriveFieldKey(dek: _dek!);
    _dbKey = await KeyDerivationService.deriveDatabaseKey(dek: _dek!);
    return _dbKey!;
  }

  /// Get the database key (must be unlocked).
  Uint8List get dbKey {
    if (_dbKey == null) throw StateError('Vault must be unlocked');
    return _dbKey!;
  }

  /// Lock the vault — zero all keys from memory.
  void lock() {
    if (_dek != null) _dek!.fillRange(0, _dek!.length, 0);
    if (_fieldKey != null) _fieldKey!.fillRange(0, _fieldKey!.length, 0);
    if (_dbKey != null) _dbKey!.fillRange(0, _dbKey!.length, 0);
    _dek = null;
    _fieldKey = null;
    _dbKey = null;
    _vaultId = null;
  }
}

/// Data returned from vault creation, to be persisted.
class VaultCreationResult {
  final Uint8List salt;
  final Uint8List recoveryKey;
  final Uint8List passwordWrappedDek;
  final Uint8List passwordNonce;
  final Uint8List recoveryWrappedDek;
  final Uint8List recoveryNonce;
  final Uint8List dbKey;

  const VaultCreationResult({
    required this.salt,
    required this.recoveryKey,
    required this.passwordWrappedDek,
    required this.passwordNonce,
    required this.recoveryWrappedDek,
    required this.recoveryNonce,
    required this.dbKey,
  });

  /// Encode the recovery key as a space-separated group of hex blocks
  /// for the user to write down.
  String get recoveryKeyDisplay {
    final hex = recoveryKey
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    final groups = <String>[];
    for (var i = 0; i < hex.length; i += 8) {
      final end = i + 8 > hex.length ? hex.length : i + 8;
      groups.add(hex.substring(i, end));
    }
    return groups.join('-');
  }
}
