import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_vault/core/database/app_database.dart';
import 'package:personal_vault/core/providers/database_provider.dart';
import 'package:personal_vault/features/vault/domain/entities/security_settings.dart';
import 'package:personal_vault/features/vault/presentation/providers/vault_state_provider.dart';

final securitySettingsProvider =
    StateNotifierProvider<SecuritySettingsNotifier, SecuritySettings?>((ref) {
  final db = ref.watch(databaseProvider);
  final vaultId = ref.watch(vaultStateProvider).vaultId;
  return SecuritySettingsNotifier(db, vaultId);
});

class SecuritySettingsNotifier extends StateNotifier<SecuritySettings?> {
  final AppDatabase _db;
  final String? _vaultId;

  SecuritySettingsNotifier(this._db, this._vaultId) : super(null) {
    _load();
  }

  Future<void> _load() async {
    if (_vaultId == null) return;
    final row = await _db.getSecuritySettings(_vaultId);
    if (row == null) return;
    state = SecuritySettings(
      vaultId: row.vaultId,
      autoLockSeconds: row.autoLockSeconds,
      clipboardClearSeconds: row.clipboardClearSeconds,
      biometricEnabled: row.biometricEnabled,
      passwordReauthDays: row.passwordReauthDays,
      screenshotBlock: row.screenshotBlock,
      maxFailedAttempts: row.maxFailedAttempts,
      failedAttemptCount: row.failedAttemptCount,
      lastFailedAt: row.lastFailedAt != null
          ? DateTime.fromMillisecondsSinceEpoch(row.lastFailedAt!)
          : null,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt),
    );
  }

  Future<void> setAutoLockSeconds(int seconds) async {
    if (_vaultId == null) return;
    await _db.updateSecuritySetting(_vaultId, 'auto_lock_seconds', seconds);
    state = state?.copyWith(
      autoLockSeconds: seconds,
      updatedAt: DateTime.now(),
    );
  }

  Future<void> setClipboardClearSeconds(int seconds) async {
    if (_vaultId == null) return;
    await _db.updateSecuritySetting(_vaultId, 'clipboard_clear_seconds', seconds);
    state = state?.copyWith(
      clipboardClearSeconds: seconds,
      updatedAt: DateTime.now(),
    );
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    if (_vaultId == null) return;
    await _db.updateSecuritySetting(_vaultId, 'biometric_enabled', enabled);
    state = state?.copyWith(
      biometricEnabled: enabled,
      updatedAt: DateTime.now(),
    );
  }

  Future<void> setScreenshotBlock(bool block) async {
    if (_vaultId == null) return;
    await _db.updateSecuritySetting(_vaultId, 'screenshot_block', block);
    state = state?.copyWith(
      screenshotBlock: block,
      updatedAt: DateTime.now(),
    );
  }
}
