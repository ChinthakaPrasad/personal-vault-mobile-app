import 'dart:convert';
import 'dart:typed_data';
import 'package:drift/drift.dart';

class VaultTable {
  final String id;
  final String name;
  final int schemaVersion;
  final String kdfAlgorithm;
  final String kdfParamsJson;
  final Uint8List kdfSalt;
  final int createdAt;
  final int updatedAt;

  VaultTable({
    required this.id,
    required this.name,
    required this.schemaVersion,
    required this.kdfAlgorithm,
    required this.kdfParamsJson,
    required this.kdfSalt,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> get kdfParams =>
      jsonDecode(kdfParamsJson) as Map<String, dynamic>;
}

class KeyEnvelopeRow {
  final String id;
  final String vaultId;
  final String kind;
  final Uint8List wrappedDek;
  final Uint8List nonce;
  final Uint8List aad;
  final int createdAt;

  KeyEnvelopeRow({
    required this.id,
    required this.vaultId,
    required this.kind,
    required this.wrappedDek,
    required this.nonce,
    required this.aad,
    required this.createdAt,
  });
}

class FolderRow {
  final String id;
  final String vaultId;
  final String? parentId;
  final String name;
  final String? description;
  final String icon;
  final String color;
  final String sortKey;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;

  FolderRow({
    required this.id,
    required this.vaultId,
    this.parentId,
    required this.name,
    this.description,
    required this.icon,
    required this.color,
    required this.sortKey,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}

class RecordRow {
  final String id;
  final String folderId;
  final String? templateId;
  final String type;
  final String title;
  final String? username;
  final String? email;
  final String? url;
  final String? description;
  final bool isFavorite;
  final String sortKey;
  final int createdAt;
  final int updatedAt;
  final int lastAccessedAt;
  final int? passwordChangedAt;
  final int? expiresAt;
  final int? deletedAt;

  RecordRow({
    required this.id,
    required this.folderId,
    this.templateId,
    required this.type,
    required this.title,
    this.username,
    this.email,
    this.url,
    this.description,
    required this.isFavorite,
    required this.sortKey,
    required this.createdAt,
    required this.updatedAt,
    required this.lastAccessedAt,
    this.passwordChangedAt,
    this.expiresAt,
    this.deletedAt,
  });
}

class RecordFieldRow {
  final String id;
  final String recordId;
  final String label;
  final String fieldType;
  final bool isSecret;
  final String? valuePlain;
  final Uint8List? valueEnc;
  final int position;

  RecordFieldRow({
    required this.id,
    required this.recordId,
    required this.label,
    required this.fieldType,
    required this.isSecret,
    this.valuePlain,
    this.valueEnc,
    required this.position,
  });
}

class AttachmentRow {
  final String id;
  final String recordId;
  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final Uint8List dataEnc;
  final Uint8List? thumbnailEnc;
  final int createdAt;

  AttachmentRow({
    required this.id,
    required this.recordId,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.dataEnc,
    this.thumbnailEnc,
    required this.createdAt,
  });
}

class SecuritySettingsRow {
  final String vaultId;
  final int autoLockSeconds;
  final int clipboardClearSeconds;
  final bool biometricEnabled;
  final int passwordReauthDays;
  final bool screenshotBlock;
  final int maxFailedAttempts;
  final int failedAttemptCount;
  final int? lastFailedAt;
  final int updatedAt;

  SecuritySettingsRow({
    required this.vaultId,
    required this.autoLockSeconds,
    required this.clipboardClearSeconds,
    required this.biometricEnabled,
    required this.passwordReauthDays,
    required this.screenshotBlock,
    required this.maxFailedAttempts,
    required this.failedAttemptCount,
    this.lastFailedAt,
    required this.updatedAt,
  });
}

/// Vault database using raw SQL through Drift's GeneratedDatabase.
/// No code generation needed.
class AppDatabase extends GeneratedDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await customStatement('''
            CREATE TABLE IF NOT EXISTS vaults (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL DEFAULT 'My Vault',
              schema_version INTEGER NOT NULL DEFAULT 1,
              kdf_algorithm TEXT NOT NULL DEFAULT 'argon2id',
              kdf_params_json TEXT NOT NULL,
              kdf_salt BLOB NOT NULL,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS key_envelopes (
              id TEXT PRIMARY KEY,
              vault_id TEXT NOT NULL REFERENCES vaults(id),
              kind TEXT NOT NULL,
              wrapped_dek BLOB NOT NULL,
              nonce BLOB NOT NULL,
              aad BLOB NOT NULL,
              created_at INTEGER NOT NULL
            )
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS security_settings (
              vault_id TEXT PRIMARY KEY REFERENCES vaults(id),
              auto_lock_seconds INTEGER NOT NULL DEFAULT 300,
              clipboard_clear_seconds INTEGER NOT NULL DEFAULT 30,
              biometric_enabled INTEGER NOT NULL DEFAULT 0,
              password_reauth_days INTEGER NOT NULL DEFAULT 7,
              screenshot_block INTEGER NOT NULL DEFAULT 1,
              max_failed_attempts INTEGER NOT NULL DEFAULT 10,
              failed_attempt_count INTEGER NOT NULL DEFAULT 0,
              last_failed_at INTEGER,
              updated_at INTEGER NOT NULL
            )
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS folders (
              id TEXT PRIMARY KEY,
              vault_id TEXT NOT NULL REFERENCES vaults(id),
              parent_id TEXT REFERENCES folders(id),
              name TEXT NOT NULL,
              description TEXT,
              icon TEXT NOT NULL DEFAULT 'folder',
              color TEXT NOT NULL DEFAULT '#4F46E5',
              sort_key TEXT NOT NULL,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL,
              deleted_at INTEGER
            )
          ''');
          await customStatement('''
            CREATE INDEX idx_folders_parent ON folders(parent_id, sort_key)
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS records (
              id TEXT PRIMARY KEY,
              folder_id TEXT NOT NULL REFERENCES folders(id),
              template_id TEXT,
              type TEXT NOT NULL,
              title TEXT NOT NULL,
              username TEXT,
              email TEXT,
              url TEXT,
              description TEXT,
              notes_enc BLOB,
              is_favorite INTEGER NOT NULL DEFAULT 0,
              sort_key TEXT NOT NULL,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL,
              last_accessed_at INTEGER NOT NULL,
              password_changed_at INTEGER,
              expires_at INTEGER,
              deleted_at INTEGER
            )
          ''');
          await customStatement('''
            CREATE INDEX idx_records_folder ON records(folder_id, sort_key)
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS record_fields (
              id TEXT PRIMARY KEY,
              record_id TEXT NOT NULL REFERENCES records(id),
              label TEXT NOT NULL,
              field_type TEXT NOT NULL,
              is_secret INTEGER NOT NULL DEFAULT 0,
              value_plain TEXT,
              value_enc BLOB,
              position INTEGER NOT NULL
            )
          ''');
          await customStatement('''
            CREATE INDEX idx_fields_record ON record_fields(record_id, position)
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS attachments (
              id TEXT PRIMARY KEY,
              record_id TEXT NOT NULL REFERENCES records(id),
              file_name TEXT NOT NULL,
              mime_type TEXT NOT NULL,
              size_bytes INTEGER NOT NULL,
              data_enc BLOB NOT NULL,
              thumbnail_enc BLOB,
              created_at INTEGER NOT NULL
            )
          ''');
          await customStatement('''
            CREATE INDEX idx_attachments_record ON attachments(record_id)
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS tags (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL UNIQUE,
              color TEXT NOT NULL,
              created_at INTEGER NOT NULL
            )
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS record_tags (
              record_id TEXT NOT NULL REFERENCES records(id),
              tag_id TEXT NOT NULL REFERENCES tags(id),
              PRIMARY KEY (record_id, tag_id)
            )
          ''');
        },
      );

  // ── Vault queries ──────────────────────────────────────────────

  Future<VaultTable?> getVault() async {
    final rows = await customSelect(
      'SELECT * FROM vaults LIMIT 1',
    ).get();
    if (rows.isEmpty) return null;
    final r = rows.first;
    return VaultTable(
      id: r.read<String>('id'),
      name: r.read<String>('name'),
      schemaVersion: r.read<int>('schema_version'),
      kdfAlgorithm: r.read<String>('kdf_algorithm'),
      kdfParamsJson: r.read<String>('kdf_params_json'),
      kdfSalt: r.read<Uint8List>('kdf_salt'),
      createdAt: r.read<int>('created_at'),
      updatedAt: r.read<int>('updated_at'),
    );
  }

  Future<void> insertVault({
    required String id,
    required String name,
    required String kdfParamsJson,
    required Uint8List kdfSalt,
    required int createdAt,
    required int updatedAt,
  }) async {
    await customInsert(
      'INSERT INTO vaults (id, name, kdf_params_json, kdf_salt, created_at, updated_at) '
      'VALUES (?, ?, ?, ?, ?, ?)',
      variables: [
        Variable.withString(id),
        Variable.withString(name),
        Variable.withString(kdfParamsJson),
        Variable.withBlob(kdfSalt),
        Variable.withInt(createdAt),
        Variable.withInt(updatedAt),
      ],
    );
  }

  Future<void> updateVaultSalt(String id, Uint8List salt) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await customUpdate(
      'UPDATE vaults SET kdf_salt = ?, updated_at = ? WHERE id = ?',
      variables: [
        Variable.withBlob(salt),
        Variable.withInt(now),
        Variable.withString(id),
      ],
    );
  }

  // ── Key envelope queries ───────────────────────────────────────

  Future<KeyEnvelopeRow?> getEnvelope(String vaultId, String kind) async {
    final rows = await customSelect(
      'SELECT * FROM key_envelopes WHERE vault_id = ? AND kind = ?',
      variables: [
        Variable.withString(vaultId),
        Variable.withString(kind),
      ],
    ).get();
    if (rows.isEmpty) return null;
    final r = rows.first;
    return KeyEnvelopeRow(
      id: r.read<String>('id'),
      vaultId: r.read<String>('vault_id'),
      kind: r.read<String>('kind'),
      wrappedDek: r.read<Uint8List>('wrapped_dek'),
      nonce: r.read<Uint8List>('nonce'),
      aad: r.read<Uint8List>('aad'),
      createdAt: r.read<int>('created_at'),
    );
  }

  Future<void> insertEnvelope({
    required String id,
    required String vaultId,
    required String kind,
    required Uint8List wrappedDek,
    required Uint8List nonce,
    required Uint8List aad,
    required int createdAt,
  }) async {
    await customInsert(
      'INSERT INTO key_envelopes (id, vault_id, kind, wrapped_dek, nonce, aad, created_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      variables: [
        Variable.withString(id),
        Variable.withString(vaultId),
        Variable.withString(kind),
        Variable.withBlob(wrappedDek),
        Variable.withBlob(nonce),
        Variable.withBlob(aad),
        Variable.withInt(createdAt),
      ],
    );
  }

  Future<void> replaceEnvelope(String vaultId, String kind, {
    required String id,
    required Uint8List wrappedDek,
    required Uint8List nonce,
    required Uint8List aad,
    required int createdAt,
  }) async {
    await customUpdate(
      'DELETE FROM key_envelopes WHERE vault_id = ? AND kind = ?',
      variables: [
        Variable.withString(vaultId),
        Variable.withString(kind),
      ],
    );
    await insertEnvelope(
      id: id,
      vaultId: vaultId,
      kind: kind,
      wrappedDek: wrappedDek,
      nonce: nonce,
      aad: aad,
      createdAt: createdAt,
    );
  }

  // ── Security settings queries ──────────────────────────────────

  Future<void> insertSecuritySettings(String vaultId, int updatedAt) async {
    await customInsert(
      'INSERT INTO security_settings (vault_id, updated_at) VALUES (?, ?)',
      variables: [
        Variable.withString(vaultId),
        Variable.withInt(updatedAt),
      ],
    );
  }

  Future<SecuritySettingsRow?> getSecuritySettings(String vaultId) async {
    final rows = await customSelect(
      'SELECT * FROM security_settings WHERE vault_id = ?',
      variables: [Variable.withString(vaultId)],
    ).get();
    if (rows.isEmpty) return null;
    return _mapSecuritySettings(rows.first);
  }

  Future<void> updateSecuritySetting(String vaultId, String column, dynamic value) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await customUpdate(
      'UPDATE security_settings SET $column = ?, updated_at = ? WHERE vault_id = ?',
      variables: [
        value is bool ? Variable.withInt(value ? 1 : 0) : (value is int ? Variable.withInt(value) : Variable.withString(value.toString())),
        Variable.withInt(now),
        Variable.withString(vaultId),
      ],
    );
  }

  Future<void> incrementFailedAttempts(String vaultId) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await customUpdate(
      'UPDATE security_settings SET failed_attempt_count = failed_attempt_count + 1, last_failed_at = ?, updated_at = ? WHERE vault_id = ?',
      variables: [
        Variable.withInt(now),
        Variable.withInt(now),
        Variable.withString(vaultId),
      ],
    );
  }

  Future<void> resetFailedAttempts(String vaultId) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await customUpdate(
      'UPDATE security_settings SET failed_attempt_count = 0, last_failed_at = NULL, updated_at = ? WHERE vault_id = ?',
      variables: [
        Variable.withInt(now),
        Variable.withString(vaultId),
      ],
    );
  }

  // ── Folder queries ─────────────────────────────────────────────

  Future<List<FolderRow>> getFolders(String vaultId, String? parentId) async {
    final sql = parentId == null
        ? 'SELECT * FROM folders WHERE vault_id = ? AND parent_id IS NULL AND deleted_at IS NULL ORDER BY sort_key'
        : 'SELECT * FROM folders WHERE vault_id = ? AND parent_id = ? AND deleted_at IS NULL ORDER BY sort_key';
    final vars = parentId == null
        ? [Variable.withString(vaultId)]
        : [Variable.withString(vaultId), Variable.withString(parentId)];
    final rows = await customSelect(sql, variables: vars).get();
    return rows.map(_mapFolder).toList();
  }

  Future<FolderRow?> getFolderById(String id) async {
    final rows = await customSelect(
      'SELECT * FROM folders WHERE id = ?',
      variables: [Variable.withString(id)],
    ).get();
    if (rows.isEmpty) return null;
    return _mapFolder(rows.first);
  }

  Future<void> insertFolder({
    required String id,
    required String vaultId,
    String? parentId,
    required String name,
    String? description,
    required String icon,
    required String color,
    required String sortKey,
    required int createdAt,
    required int updatedAt,
  }) async {
    await customInsert(
      'INSERT INTO folders (id, vault_id, parent_id, name, description, icon, color, sort_key, created_at, updated_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      variables: [
        Variable.withString(id),
        Variable.withString(vaultId),
        parentId != null ? Variable.withString(parentId) : const Variable(null),
        Variable.withString(name),
        description != null ? Variable.withString(description) : const Variable(null),
        Variable.withString(icon),
        Variable.withString(color),
        Variable.withString(sortKey),
        Variable.withInt(createdAt),
        Variable.withInt(updatedAt),
      ],
    );
  }

  Future<void> softDeleteFolder(String id) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await customUpdate(
      'UPDATE folders SET deleted_at = ?, updated_at = ? WHERE id = ?',
      variables: [
        Variable.withInt(now),
        Variable.withInt(now),
        Variable.withString(id),
      ],
    );
  }

  Future<void> updateFolder({
    required String id,
    String? name,
    String? description,
    String? icon,
    String? color,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final sets = <String>['updated_at = ?'];
    final vars = <Variable>[Variable.withInt(now)];

    if (name != null) {
      sets.add('name = ?');
      vars.add(Variable.withString(name));
    }
    if (description != null) {
      sets.add('description = ?');
      vars.add(Variable.withString(description));
    }
    if (icon != null) {
      sets.add('icon = ?');
      vars.add(Variable.withString(icon));
    }
    if (color != null) {
      sets.add('color = ?');
      vars.add(Variable.withString(color));
    }

    vars.add(Variable.withString(id));
    await customUpdate(
      'UPDATE folders SET ${sets.join(', ')} WHERE id = ?',
      variables: vars,
    );
  }

  Future<void> moveFolder(String id, String? newParentId) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await customUpdate(
      'UPDATE folders SET parent_id = ?, updated_at = ? WHERE id = ?',
      variables: [
        newParentId != null
            ? Variable.withString(newParentId)
            : const Variable(null),
        Variable.withInt(now),
        Variable.withString(id),
      ],
    );
  }

  Future<List<FolderRow>> getAllFolders(String vaultId) async {
    final rows = await customSelect(
      'SELECT * FROM folders WHERE vault_id = ? AND deleted_at IS NULL ORDER BY name',
      variables: [Variable.withString(vaultId)],
    ).get();
    return rows.map(_mapFolder).toList();
  }

  Future<int> countFolders(String vaultId) async {
    final rows = await customSelect(
      'SELECT COUNT(*) AS c FROM folders WHERE vault_id = ? AND deleted_at IS NULL',
      variables: [Variable.withString(vaultId)],
    ).get();
    return rows.first.read<int>('c');
  }

  // ── Record queries ─────────────────────────────────────────────

  Future<List<RecordRow>> getRecordsInFolder(String folderId) async {
    final rows = await customSelect(
      'SELECT * FROM records WHERE folder_id = ? AND deleted_at IS NULL ORDER BY sort_key',
      variables: [Variable.withString(folderId)],
    ).get();
    return rows.map(_mapRecord).toList();
  }

  Future<List<RecordRow>> getRecentRecords(String vaultId, {int limit = 10}) async {
    final rows = await customSelect(
      'SELECT r.* FROM records r '
      'INNER JOIN folders f ON r.folder_id = f.id '
      'WHERE f.vault_id = ? AND r.deleted_at IS NULL '
      'ORDER BY r.last_accessed_at DESC LIMIT ?',
      variables: [Variable.withString(vaultId), Variable.withInt(limit)],
    ).get();
    return rows.map(_mapRecord).toList();
  }

  Future<List<RecordRow>> getFavoriteRecords(String vaultId) async {
    final rows = await customSelect(
      'SELECT r.* FROM records r '
      'INNER JOIN folders f ON r.folder_id = f.id '
      'WHERE f.vault_id = ? AND r.is_favorite = 1 AND r.deleted_at IS NULL '
      'ORDER BY r.updated_at DESC',
      variables: [Variable.withString(vaultId)],
    ).get();
    return rows.map(_mapRecord).toList();
  }

  Future<void> insertRecord({
    required String id,
    required String folderId,
    required String type,
    required String title,
    String? username,
    String? email,
    String? url,
    String? description,
    required String sortKey,
    required int createdAt,
    required int updatedAt,
    required int lastAccessedAt,
  }) async {
    await customInsert(
      'INSERT INTO records (id, folder_id, type, title, username, email, url, description, sort_key, created_at, updated_at, last_accessed_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      variables: [
        Variable.withString(id),
        Variable.withString(folderId),
        Variable.withString(type),
        Variable.withString(title),
        username != null ? Variable.withString(username) : const Variable(null),
        email != null ? Variable.withString(email) : const Variable(null),
        url != null ? Variable.withString(url) : const Variable(null),
        description != null ? Variable.withString(description) : const Variable(null),
        Variable.withString(sortKey),
        Variable.withInt(createdAt),
        Variable.withInt(updatedAt),
        Variable.withInt(lastAccessedAt),
      ],
    );
  }

  Future<void> softDeleteRecord(String id) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await customUpdate(
      'UPDATE records SET deleted_at = ?, updated_at = ? WHERE id = ?',
      variables: [
        Variable.withInt(now),
        Variable.withInt(now),
        Variable.withString(id),
      ],
    );
  }

  Future<void> toggleFavorite(String id, bool isFavorite) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await customUpdate(
      'UPDATE records SET is_favorite = ?, updated_at = ? WHERE id = ?',
      variables: [
        Variable.withInt(isFavorite ? 1 : 0),
        Variable.withInt(now),
        Variable.withString(id),
      ],
    );
  }

  Future<int> countRecords(String vaultId) async {
    final rows = await customSelect(
      'SELECT COUNT(*) AS c FROM records r '
      'INNER JOIN folders f ON r.folder_id = f.id '
      'WHERE f.vault_id = ? AND r.deleted_at IS NULL',
      variables: [Variable.withString(vaultId)],
    ).get();
    return rows.first.read<int>('c');
  }

  Future<int> countFavorites(String vaultId) async {
    final rows = await customSelect(
      'SELECT COUNT(*) AS c FROM records r '
      'INNER JOIN folders f ON r.folder_id = f.id '
      'WHERE f.vault_id = ? AND r.is_favorite = 1 AND r.deleted_at IS NULL',
      variables: [Variable.withString(vaultId)],
    ).get();
    return rows.first.read<int>('c');
  }

  Future<List<RecordRow>> searchRecords(String vaultId, String query) async {
    final pattern = '%$query%';
    final rows = await customSelect(
      'SELECT r.* FROM records r '
      'INNER JOIN folders f ON r.folder_id = f.id '
      'WHERE f.vault_id = ? AND r.deleted_at IS NULL '
      'AND (r.title LIKE ? OR r.username LIKE ? OR r.email LIKE ? OR r.url LIKE ?) '
      'ORDER BY r.updated_at DESC LIMIT 50',
      variables: [
        Variable.withString(vaultId),
        Variable.withString(pattern),
        Variable.withString(pattern),
        Variable.withString(pattern),
        Variable.withString(pattern),
      ],
    ).get();
    return rows.map(_mapRecord).toList();
  }

  // ── Record field queries ───────────────────────────────────────

  Future<List<RecordFieldRow>> getFieldsForRecord(String recordId) async {
    final rows = await customSelect(
      'SELECT * FROM record_fields WHERE record_id = ? ORDER BY position',
      variables: [Variable.withString(recordId)],
    ).get();
    return rows.map(_mapField).toList();
  }

  Future<void> insertField({
    required String id,
    required String recordId,
    required String label,
    required String fieldType,
    required bool isSecret,
    String? valuePlain,
    Uint8List? valueEnc,
    required int position,
  }) async {
    await customInsert(
      'INSERT INTO record_fields (id, record_id, label, field_type, is_secret, value_plain, value_enc, position) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      variables: [
        Variable.withString(id),
        Variable.withString(recordId),
        Variable.withString(label),
        Variable.withString(fieldType),
        Variable.withInt(isSecret ? 1 : 0),
        valuePlain != null ? Variable.withString(valuePlain) : const Variable(null),
        valueEnc != null ? Variable.withBlob(valueEnc) : const Variable(null),
        Variable.withInt(position),
      ],
    );
  }

  // ── Attachment queries ─────────────────────────────────────────

  Future<List<AttachmentRow>> getAttachmentsForRecord(String recordId) async {
    final rows = await customSelect(
      'SELECT * FROM attachments WHERE record_id = ? ORDER BY created_at',
      variables: [Variable.withString(recordId)],
    ).get();
    return rows.map(_mapAttachment).toList();
  }

  Future<AttachmentRow?> getAttachment(String id) async {
    final rows = await customSelect(
      'SELECT * FROM attachments WHERE id = ?',
      variables: [Variable.withString(id)],
    ).get();
    if (rows.isEmpty) return null;
    return _mapAttachment(rows.first);
  }

  Future<void> insertAttachment({
    required String id,
    required String recordId,
    required String fileName,
    required String mimeType,
    required int sizeBytes,
    required Uint8List dataEnc,
    Uint8List? thumbnailEnc,
    required int createdAt,
  }) async {
    await customInsert(
      'INSERT INTO attachments (id, record_id, file_name, mime_type, size_bytes, data_enc, thumbnail_enc, created_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      variables: [
        Variable.withString(id),
        Variable.withString(recordId),
        Variable.withString(fileName),
        Variable.withString(mimeType),
        Variable.withInt(sizeBytes),
        Variable.withBlob(dataEnc),
        thumbnailEnc != null ? Variable.withBlob(thumbnailEnc) : const Variable(null),
        Variable.withInt(createdAt),
      ],
    );
  }

  Future<void> deleteAttachment(String id) async {
    await customUpdate(
      'DELETE FROM attachments WHERE id = ?',
      variables: [Variable.withString(id)],
    );
  }

  Future<int> countAttachmentsForRecord(String recordId) async {
    final rows = await customSelect(
      'SELECT COUNT(*) AS c FROM attachments WHERE record_id = ?',
      variables: [Variable.withString(recordId)],
    ).get();
    return rows.first.read<int>('c');
  }

  // ── Mappers ────────────────────────────────────────────────────

  FolderRow _mapFolder(QueryRow r) {
    return FolderRow(
      id: r.read<String>('id'),
      vaultId: r.read<String>('vault_id'),
      parentId: r.readNullable<String>('parent_id'),
      name: r.read<String>('name'),
      description: r.readNullable<String>('description'),
      icon: r.read<String>('icon'),
      color: r.read<String>('color'),
      sortKey: r.read<String>('sort_key'),
      createdAt: r.read<int>('created_at'),
      updatedAt: r.read<int>('updated_at'),
      deletedAt: r.readNullable<int>('deleted_at'),
    );
  }

  RecordRow _mapRecord(QueryRow r) {
    return RecordRow(
      id: r.read<String>('id'),
      folderId: r.read<String>('folder_id'),
      templateId: r.readNullable<String>('template_id'),
      type: r.read<String>('type'),
      title: r.read<String>('title'),
      username: r.readNullable<String>('username'),
      email: r.readNullable<String>('email'),
      url: r.readNullable<String>('url'),
      description: r.readNullable<String>('description'),
      isFavorite: r.read<int>('is_favorite') == 1,
      sortKey: r.read<String>('sort_key'),
      createdAt: r.read<int>('created_at'),
      updatedAt: r.read<int>('updated_at'),
      lastAccessedAt: r.read<int>('last_accessed_at'),
      passwordChangedAt: r.readNullable<int>('password_changed_at'),
      expiresAt: r.readNullable<int>('expires_at'),
      deletedAt: r.readNullable<int>('deleted_at'),
    );
  }

  RecordFieldRow _mapField(QueryRow r) {
    return RecordFieldRow(
      id: r.read<String>('id'),
      recordId: r.read<String>('record_id'),
      label: r.read<String>('label'),
      fieldType: r.read<String>('field_type'),
      isSecret: r.read<int>('is_secret') == 1,
      valuePlain: r.readNullable<String>('value_plain'),
      valueEnc: r.readNullable<Uint8List>('value_enc'),
      position: r.read<int>('position'),
    );
  }

  AttachmentRow _mapAttachment(QueryRow r) {
    return AttachmentRow(
      id: r.read<String>('id'),
      recordId: r.read<String>('record_id'),
      fileName: r.read<String>('file_name'),
      mimeType: r.read<String>('mime_type'),
      sizeBytes: r.read<int>('size_bytes'),
      dataEnc: r.read<Uint8List>('data_enc'),
      thumbnailEnc: r.readNullable<Uint8List>('thumbnail_enc'),
      createdAt: r.read<int>('created_at'),
    );
  }

  SecuritySettingsRow _mapSecuritySettings(QueryRow r) {
    return SecuritySettingsRow(
      vaultId: r.read<String>('vault_id'),
      autoLockSeconds: r.read<int>('auto_lock_seconds'),
      clipboardClearSeconds: r.read<int>('clipboard_clear_seconds'),
      biometricEnabled: r.read<int>('biometric_enabled') == 1,
      passwordReauthDays: r.read<int>('password_reauth_days'),
      screenshotBlock: r.read<int>('screenshot_block') == 1,
      maxFailedAttempts: r.read<int>('max_failed_attempts'),
      failedAttemptCount: r.read<int>('failed_attempt_count'),
      lastFailedAt: r.readNullable<int>('last_failed_at'),
      updatedAt: r.read<int>('updated_at'),
    );
  }
}
