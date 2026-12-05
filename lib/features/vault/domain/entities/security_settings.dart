class SecuritySettings {
  final String vaultId;
  final int autoLockSeconds;
  final int clipboardClearSeconds;
  final bool biometricEnabled;
  final int passwordReauthDays;
  final bool screenshotBlock;
  final int maxFailedAttempts;
  final int failedAttemptCount;
  final DateTime? lastFailedAt;
  final DateTime updatedAt;

  const SecuritySettings({
    required this.vaultId,
    this.autoLockSeconds = 300,
    this.clipboardClearSeconds = 30,
    this.biometricEnabled = false,
    this.passwordReauthDays = 7,
    this.screenshotBlock = true,
    this.maxFailedAttempts = 10,
    this.failedAttemptCount = 0,
    this.lastFailedAt,
    required this.updatedAt,
  });

  SecuritySettings copyWith({
    int? autoLockSeconds,
    int? clipboardClearSeconds,
    bool? biometricEnabled,
    int? passwordReauthDays,
    bool? screenshotBlock,
    int? maxFailedAttempts,
    int? failedAttemptCount,
    DateTime? lastFailedAt,
    DateTime? updatedAt,
  }) {
    return SecuritySettings(
      vaultId: vaultId,
      autoLockSeconds: autoLockSeconds ?? this.autoLockSeconds,
      clipboardClearSeconds:
          clipboardClearSeconds ?? this.clipboardClearSeconds,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      passwordReauthDays: passwordReauthDays ?? this.passwordReauthDays,
      screenshotBlock: screenshotBlock ?? this.screenshotBlock,
      maxFailedAttempts: maxFailedAttempts ?? this.maxFailedAttempts,
      failedAttemptCount: failedAttemptCount ?? this.failedAttemptCount,
      lastFailedAt: lastFailedAt ?? this.lastFailedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
