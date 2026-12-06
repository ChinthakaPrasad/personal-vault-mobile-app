import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_vault/core/constants/app_constants.dart';
import 'package:personal_vault/core/providers/crypto_provider.dart';
import 'package:personal_vault/core/providers/repository_providers.dart';
import 'package:personal_vault/core/security/id_generator.dart';
import 'package:personal_vault/core/security/vault_crypto_engine.dart';
import 'package:personal_vault/features/authentication/services/biometric_service.dart';

enum VaultStatus { noVault, locked, unlocked, loading, error }

class VaultState {
  final VaultStatus status;
  final String? vaultId;
  final String? errorMessage;
  final VaultCreationResult? creationResult;

  const VaultState({
    required this.status,
    this.vaultId,
    this.errorMessage,
    this.creationResult,
  });

  factory VaultState.initial() =>
      const VaultState(status: VaultStatus.loading);

  VaultState copyWith({
    VaultStatus? status,
    String? vaultId,
    String? errorMessage,
    VaultCreationResult? creationResult,
  }) {
    return VaultState(
      status: status ?? this.status,
      vaultId: vaultId ?? this.vaultId,
      errorMessage: errorMessage,
      creationResult: creationResult,
    );
  }
}

class VaultStateNotifier extends StateNotifier<VaultState> {
  final VaultCryptoEngine _crypto;
  final Ref _ref;

  VaultStateNotifier(this._crypto, this._ref) : super(VaultState.initial()) {
    _init();
  }

  Future<void> _init() async {
    final repo = _ref.read(vaultRepositoryProvider);
    final hasVault = await repo.hasVault();
    state = VaultState(
      status: hasVault ? VaultStatus.locked : VaultStatus.noVault,
    );
  }

  static int get _argon2Memory =>
      kIsWeb ? AppConstants.argon2MemoryWeb : AppConstants.argon2Memory;
  static int get _argon2Iterations =>
      kIsWeb ? AppConstants.argon2IterationsWeb : AppConstants.argon2Iterations;

  Future<VaultCreationResult?> createVault(String masterPassword) async {
    state = state.copyWith(status: VaultStatus.loading);
    try {
      final vaultId = IdGenerator.newId();
      final result = await _crypto.createVault(
        vaultId: vaultId,
        masterPassword: masterPassword,
        argon2Memory: _argon2Memory,
        argon2Iterations: _argon2Iterations,
      );

      final repo = _ref.read(vaultRepositoryProvider);
      await repo.createVault(
        vaultId: vaultId,
        salt: result.salt,
        cryptoResult: result,
      );

      state = VaultState(
        status: VaultStatus.unlocked,
        vaultId: vaultId,
        creationResult: result,
      );

      return result;
    } catch (e) {
      state = VaultState(
        status: VaultStatus.error,
        errorMessage: 'Failed to create vault',
      );
      return null;
    }
  }

  Future<bool> unlock(String password) async {
    state = state.copyWith(status: VaultStatus.loading);
    try {
      final repo = _ref.read(vaultRepositoryProvider);
      final vault = await repo.getVault();
      if (vault == null) {
        state = const VaultState(status: VaultStatus.noVault);
        return false;
      }

      final envelope = await repo.getPasswordEnvelope(vault.id);
      if (envelope == null) {
        state = VaultState(
          status: VaultStatus.error,
          errorMessage: 'No password envelope found',
        );
        return false;
      }

      await _crypto.unlockWithPassword(
        vaultId: vault.id,
        password: password,
        salt: Uint8List.fromList(vault.kdfSalt),
        wrappedDek: Uint8List.fromList(envelope.wrappedDek),
        nonce: Uint8List.fromList(envelope.nonce),
        argon2Memory: _argon2Memory,
        argon2Iterations: _argon2Iterations,
      );

      state = VaultState(
        status: VaultStatus.unlocked,
        vaultId: vault.id,
      );
      return true;
    } catch (e) {
      state = VaultState(
        status: VaultStatus.locked,
        errorMessage: 'Incorrect password',
      );
      return false;
    }
  }

  Future<bool> unlockWithBiometric() async {
    final repo = _ref.read(vaultRepositoryProvider);
    final vault = await repo.getVault();
    if (vault == null) return false;

    final authenticated = await BiometricService.authenticate();
    if (!authenticated) return false;

    final storedDek = await BiometricService.retrieveDekFromBiometric();
    if (storedDek == null) return false;

    try {
      await _crypto.restoreFromDek(vaultId: vault.id, dek: storedDek);
      state = VaultState(
        status: VaultStatus.unlocked,
        vaultId: vault.id,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> enableBiometric() async {
    final dek = _crypto.dek;
    if (dek == null) return;
    await BiometricService.storeDekForBiometric(dek);
  }

  Future<void> disableBiometric() async {
    await BiometricService.clearStoredDek();
  }

  void lock() {
    _crypto.lock();
    state = VaultState(
      status: VaultStatus.locked,
      vaultId: state.vaultId,
    );
  }

  void clearCreationResult() {
    state = state.copyWith(creationResult: null);
  }
}

final vaultStateProvider =
    StateNotifierProvider<VaultStateNotifier, VaultState>((ref) {
  return VaultStateNotifier(
    ref.watch(cryptoEngineProvider),
    ref,
  );
});
