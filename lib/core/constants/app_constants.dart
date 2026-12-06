/// Application-wide constants.
///
/// Never put secrets, keys, or passwords here.
abstract final class AppConstants {
  // ── Branding ───────────────────────────────────────────────────────
  static const String appName = 'Personal Vault';
  static const String companyName = 'Lumizec';
  static const String appVersion = '1.0.0';
  static const String buildNumber = '1';

  // ── Security defaults ──────────────────────────────────────────────
  static const int defaultAutoLockSeconds = 300; // 5 minutes
  static const int defaultClipboardClearSeconds = 30;
  static const int defaultPasswordReauthDays = 7;
  static const int maxFailedAttempts = 10;
  static const int minMasterPasswordLength = 12;
  static const int maxMasterPasswordLength = 128;

  // ── Argon2id defaults (tuned per real device benchmarks) ───────────
  static const int argon2Memory = 65536; // 64 MiB
  static const int argon2Iterations = 3;
  static const int argon2Parallelism = 1;
  static const int argon2KeyLength = 32; // 256 bits

  // ── Argon2id web fallback (pure Dart is too slow for 64 MiB) ──────
  static const int argon2MemoryWeb = 4096; // 4 MiB
  static const int argon2IterationsWeb = 2;

  // ── Database ───────────────────────────────────────────────────────
  static const String databaseName = 'vault.db';
  static const int databaseVersion = 1;

  // ── Attachments ────────────────────────────────────────────────────
  static const int maxAttachmentSizeBytes = 25 * 1024 * 1024; // 25 MB
  static const int attachmentChunkSize = 65536; // 64 KiB
  static const List<String> allowedAttachmentExtensions = [
    'jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp', // Images
    'pdf', 'txt', 'md', // Documents
    'json', 'xml', 'csv', // Data
  ];

  // ── Folders ────────────────────────────────────────────────────────
  static const int maxFolderDepth = 32;
  static const int maxFolderNameLength = 100;

  // ── Records ────────────────────────────────────────────────────────
  static const int maxRecordTitleLength = 200;
  static const int maxCustomFieldsPerRecord = 50;
  static const int maxTagsPerRecord = 20;
  static const int maxTagNameLength = 50;

  // ── Password generator ─────────────────────────────────────────────
  static const int defaultPasswordLength = 20;
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;

  // ── Password history ───────────────────────────────────────────────
  static const int maxPasswordHistoryPerField = 20;

  // ── Backup ─────────────────────────────────────────────────────────
  static const String backupFileExtension = '.pvbk';
  static const String backupMagic = 'PVAULT';
  static const int backupFormatVersion = 1;

  // ── Trash ──────────────────────────────────────────────────────────
  static const int trashRetentionDays = 30;

  // ── UI ─────────────────────────────────────────────────────────────
  static const int searchDebounceMs = 300;
  static const int animationDurationMs = 300;
  static const int fastAnimationDurationMs = 150;
}
