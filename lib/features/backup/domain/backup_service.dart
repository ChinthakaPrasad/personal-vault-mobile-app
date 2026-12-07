import 'dart:convert';
import 'dart:typed_data';

import 'package:personal_vault/core/database/app_database.dart';
import 'package:personal_vault/core/security/crypto_service.dart';
import 'package:personal_vault/core/security/key_derivation_service.dart';
import 'package:personal_vault/core/security/vault_crypto_engine.dart';
import 'package:personal_vault/features/backup/domain/backup_data.dart';

class BackupService {
  final AppDatabase _db;
  final VaultCryptoEngine _crypto;

  BackupService({required AppDatabase db, required VaultCryptoEngine crypto})
      : _db = db,
        _crypto = crypto;

  /// Export the entire vault as an encrypted backup.
  ///
  /// The vault must be unlocked. Secret fields are decrypted so the backup
  /// is portable (not tied to the original key hierarchy). The JSON payload
  /// is then encrypted with a key derived from [backupPassword] via Argon2id.
  ///
  /// Returns the encrypted backup file bytes:
  /// `magic(6) ‖ version(1) ‖ salt(16) ‖ cipherBlob(N)`
  Future<Uint8List> exportVault({
    required String vaultId,
    required String backupPassword,
  }) async {
    if (!_crypto.isUnlocked) {
      throw StateError('Vault must be unlocked to export');
    }

    final vault = await _db.getVault();
    if (vault == null) throw StateError('Vault not found');

    final folders = await _db.getAllFolders(vaultId);

    final allRecords = <RecordRow>[];
    for (final folder in folders) {
      final records = await _db.getRecordsInFolder(folder.id);
      allRecords.addAll(records);
    }

    final allFields = <BackupRecordField>[];
    final allAttachments = <BackupAttachment>[];

    for (final record in allRecords) {
      final fields = await _db.getFieldsForRecord(record.id);
      for (final field in fields) {
        String? decryptedValue;
        if (field.isSecret && field.valueEnc != null) {
          decryptedValue = await _crypto.decryptField(field.valueEnc!);
        }
        allFields.add(BackupRecordField(
          id: field.id,
          recordId: field.recordId,
          label: field.label,
          fieldType: field.fieldType,
          isSecret: field.isSecret,
          valuePlain: field.valuePlain,
          valueDecrypted: decryptedValue,
          position: field.position,
        ));
      }

      final attachments = await _db.getAttachmentsForRecord(record.id);
      for (final att in attachments) {
        Uint8List decryptedData;
        try {
          decryptedData = await CryptoService.decrypt(
            cipherBlob: att.dataEnc,
            key: _crypto.dbKey,
          );
        } catch (_) {
          decryptedData = att.dataEnc;
        }
        Uint8List? decryptedThumb;
        if (att.thumbnailEnc != null) {
          try {
            decryptedThumb = await CryptoService.decrypt(
              cipherBlob: att.thumbnailEnc!,
              key: _crypto.dbKey,
            );
          } catch (_) {
            decryptedThumb = att.thumbnailEnc;
          }
        }
        allAttachments.add(BackupAttachment(
          id: att.id,
          recordId: att.recordId,
          fileName: att.fileName,
          mimeType: att.mimeType,
          sizeBytes: att.sizeBytes,
          dataBase64: base64Encode(decryptedData),
          thumbnailBase64:
              decryptedThumb != null ? base64Encode(decryptedThumb) : null,
          createdAt: att.createdAt,
        ));
      }
    }

    final backup = VaultBackup(
      version: BackupFileHeader.currentVersion,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      vaultName: vault.name,
      folders: folders
          .map((f) => BackupFolder(
                id: f.id,
                parentId: f.parentId,
                name: f.name,
                description: f.description,
                icon: f.icon,
                color: f.color,
                sortKey: f.sortKey,
                createdAt: f.createdAt,
                updatedAt: f.updatedAt,
              ))
          .toList(),
      records: allRecords
          .map((r) => BackupRecord(
                id: r.id,
                folderId: r.folderId,
                type: r.type,
                title: r.title,
                username: r.username,
                email: r.email,
                url: r.url,
                description: r.description,
                isFavorite: r.isFavorite,
                sortKey: r.sortKey,
                createdAt: r.createdAt,
                updatedAt: r.updatedAt,
                lastAccessedAt: r.lastAccessedAt,
                passwordChangedAt: r.passwordChangedAt,
                expiresAt: r.expiresAt,
              ))
          .toList(),
      fields: allFields,
      attachments: allAttachments,
    );

    final jsonBytes = utf8.encode(jsonEncode(backup.toJson()));

    final salt = CryptoService.randomBytes(16);
    final backupKey = await KeyDerivationService.deriveKekFromPassword(
      password: backupPassword,
      salt: salt,
      memory: 65536,
      iterations: 3,
    );
    final cipherBlob = await CryptoService.encrypt(
      plaintext: Uint8List.fromList(jsonBytes),
      key: backupKey,
    );

    // magic(6) + version(1) + salt(16) + cipherBlob
    final magicBytes = utf8.encode(BackupFileHeader.magic);
    final result = Uint8List(
      magicBytes.length + 1 + salt.length + cipherBlob.length,
    );
    var offset = 0;
    result.setAll(offset, magicBytes);
    offset += magicBytes.length;
    result[offset] = BackupFileHeader.currentVersion;
    offset += 1;
    result.setAll(offset, salt);
    offset += salt.length;
    result.setAll(offset, cipherBlob);

    return result;
  }

  /// Decrypt and parse a backup file. Does not modify the database.
  Future<VaultBackup> decryptBackup({
    required Uint8List fileBytes,
    required String backupPassword,
  }) async {
    _validateFileHeader(fileBytes);

    final salt = fileBytes.sublist(7, 23);
    final cipherBlob = fileBytes.sublist(23);

    final backupKey = await KeyDerivationService.deriveKekFromPassword(
      password: backupPassword,
      salt: Uint8List.fromList(salt),
      memory: 65536,
      iterations: 3,
    );

    final plaintext = await CryptoService.decrypt(
      cipherBlob: Uint8List.fromList(cipherBlob),
      key: backupKey,
    );

    final json = jsonDecode(utf8.decode(plaintext)) as Map<String, dynamic>;
    return VaultBackup.fromJson(json);
  }

  /// Import a decrypted backup into the current vault.
  ///
  /// The vault must be unlocked. Secret field values are re-encrypted
  /// with the current vault's field key. Existing records with the same
  /// ID are skipped (no overwrite).
  Future<ImportResult> importBackup({
    required String vaultId,
    required VaultBackup backup,
  }) async {
    if (!_crypto.isUnlocked) {
      throw StateError('Vault must be unlocked to import');
    }

    var foldersImported = 0;
    var recordsImported = 0;
    var fieldsImported = 0;
    var attachmentsImported = 0;
    var skipped = 0;

    for (final folder in backup.folders) {
      final existing = await _db.getFolderById(folder.id);
      if (existing != null) {
        skipped++;
        continue;
      }
      await _db.insertFolder(
        id: folder.id,
        vaultId: vaultId,
        parentId: folder.parentId,
        name: folder.name,
        description: folder.description,
        icon: folder.icon,
        color: folder.color,
        sortKey: folder.sortKey,
        createdAt: folder.createdAt,
        updatedAt: folder.updatedAt,
      );
      foldersImported++;
    }

    for (final record in backup.records) {
      final existingFolder = await _db.getFolderById(record.folderId);
      if (existingFolder == null) {
        skipped++;
        continue;
      }
      try {
        await _db.insertRecord(
          id: record.id,
          folderId: record.folderId,
          type: record.type,
          title: record.title,
          username: record.username,
          email: record.email,
          url: record.url,
          description: record.description,
          sortKey: record.sortKey,
          createdAt: record.createdAt,
          updatedAt: record.updatedAt,
          lastAccessedAt: record.lastAccessedAt,
        );
        if (record.isFavorite) {
          await _db.toggleFavorite(record.id, true);
        }
        recordsImported++;
      } catch (_) {
        skipped++;
      }
    }

    for (final field in backup.fields) {
      Uint8List? encValue;
      if (field.isSecret && field.valueDecrypted != null) {
        encValue = await _crypto.encryptField(field.valueDecrypted!);
      }
      try {
        await _db.insertField(
          id: field.id,
          recordId: field.recordId,
          label: field.label,
          fieldType: field.fieldType,
          isSecret: field.isSecret,
          valuePlain: field.valuePlain,
          valueEnc: encValue,
          position: field.position,
        );
        fieldsImported++;
      } catch (_) {
        skipped++;
      }
    }

    for (final att in backup.attachments) {
      final dataBytes = base64Decode(att.dataBase64);
      final encData = await CryptoService.encrypt(
        plaintext: Uint8List.fromList(dataBytes),
        key: _crypto.dbKey,
      );
      Uint8List? encThumb;
      if (att.thumbnailBase64 != null) {
        final thumbBytes = base64Decode(att.thumbnailBase64!);
        encThumb = await CryptoService.encrypt(
          plaintext: Uint8List.fromList(thumbBytes),
          key: _crypto.dbKey,
        );
      }
      try {
        await _db.insertAttachment(
          id: att.id,
          recordId: att.recordId,
          fileName: att.fileName,
          mimeType: att.mimeType,
          sizeBytes: att.sizeBytes,
          dataEnc: encData,
          thumbnailEnc: encThumb,
          createdAt: att.createdAt,
        );
        attachmentsImported++;
      } catch (_) {
        skipped++;
      }
    }

    return ImportResult(
      foldersImported: foldersImported,
      recordsImported: recordsImported,
      fieldsImported: fieldsImported,
      attachmentsImported: attachmentsImported,
      skipped: skipped,
    );
  }

  void _validateFileHeader(Uint8List fileBytes) {
    if (fileBytes.length < 23) {
      throw const FormatException('File too small to be a valid backup');
    }
    final magic = utf8.decode(fileBytes.sublist(0, 6));
    if (magic != BackupFileHeader.magic) {
      throw const FormatException('Not a Personal Vault backup file');
    }
    final version = fileBytes[6];
    if (version > BackupFileHeader.currentVersion) {
      throw FormatException(
        'Backup version $version is not supported (max ${BackupFileHeader.currentVersion})',
      );
    }
  }
}

class ImportResult {
  final int foldersImported;
  final int recordsImported;
  final int fieldsImported;
  final int attachmentsImported;
  final int skipped;

  const ImportResult({
    required this.foldersImported,
    required this.recordsImported,
    required this.fieldsImported,
    required this.attachmentsImported,
    required this.skipped,
  });

  int get totalImported =>
      foldersImported + recordsImported + fieldsImported + attachmentsImported;
}
