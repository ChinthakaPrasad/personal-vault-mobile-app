/// Base exception for all application errors.
///
/// Every exception carries a user-facing [message] and an optional
/// [debugMessage] that is logged but never shown to the user.
/// Sensitive information must never appear in [message].
sealed class AppException implements Exception {
  const AppException({
    required this.message,
    this.debugMessage,
    this.cause,
  });

  /// User-facing error message. Must NOT contain sensitive data.
  final String message;

  /// Debug-only message for logging. May contain technical details
  /// but must still avoid passwords, keys, or plaintext secrets.
  final String? debugMessage;

  /// The underlying exception, if any.
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

// ── Authentication ─────────────────────────────────────────────────────

class AuthenticationException extends AppException {
  const AuthenticationException({
    required super.message,
    super.debugMessage,
    super.cause,
  });
}

class VaultLockedException extends AppException {
  const VaultLockedException()
      : super(message: 'Vault is locked. Please authenticate.');
}

class BiometricException extends AppException {
  const BiometricException({
    required super.message,
    super.debugMessage,
    super.cause,
  });
}

// ── Cryptography ───────────────────────────────────────────────────────

class CryptoException extends AppException {
  const CryptoException({
    required super.message,
    super.debugMessage,
    super.cause,
  });
}

class KeyDerivationException extends AppException {
  const KeyDerivationException({
    required super.message,
    super.debugMessage,
    super.cause,
  });
}

class DecryptionException extends AppException {
  const DecryptionException({
    super.message = 'Failed to decrypt data. The password may be incorrect.',
    super.debugMessage,
    super.cause,
  });
}

// ── Database ───────────────────────────────────────────────────────────

class DatabaseException extends AppException {
  const DatabaseException({
    required super.message,
    super.debugMessage,
    super.cause,
  });
}

class MigrationException extends AppException {
  const MigrationException({
    required super.message,
    super.debugMessage,
    super.cause,
  });
}

// ── Storage ────────────────────────────────────────────────────────────

class StorageException extends AppException {
  const StorageException({
    required super.message,
    super.debugMessage,
    super.cause,
  });
}

class AttachmentException extends AppException {
  const AttachmentException({
    required super.message,
    super.debugMessage,
    super.cause,
  });
}

// ── Validation ─────────────────────────────────────────────────────────

class ValidationException extends AppException {
  const ValidationException({
    required super.message,
    super.debugMessage,
  });
}

// ── Backup ─────────────────────────────────────────────────────────────

class BackupException extends AppException {
  const BackupException({
    required super.message,
    super.debugMessage,
    super.cause,
  });
}

class BackupVersionException extends AppException {
  const BackupVersionException({
    required super.message,
    super.debugMessage,
  });
}
