import 'dart:convert';
import 'dart:typed_data';
import 'package:personal_vault/core/database/app_database.dart';
import 'package:personal_vault/core/security/crypto_service.dart';
import 'package:personal_vault/core/security/id_generator.dart';
import 'package:personal_vault/core/security/vault_crypto_engine.dart';
import 'package:personal_vault/core/constants/app_constants.dart';

class VaultRepository {
  final AppDatabase _db;

  VaultRepository(this._db);

  Future<VaultTable?> getVault() => _db.getVault();

  Future<bool> hasVault() async => (await _db.getVault()) != null;

  Future<void> createVault({
    required String vaultId,
    required Uint8List salt,
    required VaultCreationResult cryptoResult,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final kdfParams = jsonEncode({
      'memory': AppConstants.argon2Memory,
      'iterations': AppConstants.argon2Iterations,
      'parallelism': AppConstants.argon2Parallelism,
    });

    await _db.insertVault(
      id: vaultId,
      name: 'My Vault',
      kdfParamsJson: kdfParams,
      kdfSalt: salt,
      createdAt: now,
      updatedAt: now,
    );

    final passwordAad = CryptoService.buildAad(
      vaultId: vaultId,
      purpose: 'dek-wrap-password',
    );
    final recoveryAad = CryptoService.buildAad(
      vaultId: vaultId,
      purpose: 'dek-wrap-recovery',
    );

    await _db.insertEnvelope(
      id: IdGenerator.newId(),
      vaultId: vaultId,
      kind: 'password',
      wrappedDek: cryptoResult.passwordWrappedDek,
      nonce: cryptoResult.passwordNonce,
      aad: passwordAad,
      createdAt: now,
    );

    await _db.insertEnvelope(
      id: IdGenerator.newId(),
      vaultId: vaultId,
      kind: 'recovery',
      wrappedDek: cryptoResult.recoveryWrappedDek,
      nonce: cryptoResult.recoveryNonce,
      aad: recoveryAad,
      createdAt: now,
    );

    await _db.insertSecuritySettings(vaultId, now);
  }

  Future<KeyEnvelopeRow?> getPasswordEnvelope(String vaultId) =>
      _db.getEnvelope(vaultId, 'password');

  Future<KeyEnvelopeRow?> getRecoveryEnvelope(String vaultId) =>
      _db.getEnvelope(vaultId, 'recovery');

  Future<void> replacePasswordEnvelope({
    required String vaultId,
    required Uint8List wrappedDek,
    required Uint8List nonce,
    required Uint8List newSalt,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final aad = CryptoService.buildAad(
      vaultId: vaultId,
      purpose: 'dek-wrap-password',
    );

    await _db.replaceEnvelope(vaultId, 'password',
      id: IdGenerator.newId(),
      wrappedDek: wrappedDek,
      nonce: nonce,
      aad: aad,
      createdAt: now,
    );

    await _db.updateVaultSalt(vaultId, newSalt);
  }
}
