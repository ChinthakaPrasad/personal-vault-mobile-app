import 'dart:typed_data';
import 'package:personal_vault/core/database/app_database.dart';
import 'package:personal_vault/core/security/id_generator.dart';
import 'package:personal_vault/core/security/vault_crypto_engine.dart';
import 'package:personal_vault/features/records/domain/entities/record.dart'
    as domain;
import 'package:personal_vault/features/records/domain/entities/record_field.dart'
    as domain;

class RecordRepository {
  final AppDatabase _db;
  final VaultCryptoEngine _crypto;

  RecordRepository(this._db, this._crypto);

  Future<List<domain.VaultRecord>> getRecordsInFolder(String folderId) async {
    final rows = await _db.getRecordsInFolder(folderId);
    return rows.map(_toDomain).toList();
  }

  Future<List<domain.VaultRecord>> getFavorites(String vaultId) async {
    final rows = await _db.getFavoriteRecords(vaultId);
    return rows.map(_toDomain).toList();
  }

  Future<List<domain.VaultRecord>> getRecent(String vaultId,
      {int limit = 10}) async {
    final rows = await _db.getRecentRecords(vaultId, limit: limit);
    return rows.map(_toDomain).toList();
  }

  Future<domain.VaultRecord> createRecord({
    required String folderId,
    required String type,
    required String title,
    String? username,
    String? email,
    String? url,
    String? description,
    required List<({String label, String fieldType, bool isSecret, String? value})>
        fields,
  }) async {
    final id = IdGenerator.newId();
    final now = DateTime.now().millisecondsSinceEpoch;
    final sortKey = now.toRadixString(36);

    await _db.insertRecord(
      id: id,
      folderId: folderId,
      type: type,
      title: title,
      username: username,
      email: email,
      url: url,
      description: description,
      sortKey: sortKey,
      createdAt: now,
      updatedAt: now,
      lastAccessedAt: now,
    );

    for (var i = 0; i < fields.length; i++) {
      final f = fields[i];
      Uint8List? encValue;
      String? plainValue;

      if (f.isSecret && f.value != null && f.value!.isNotEmpty) {
        encValue = await _crypto.encryptField(f.value!);
      } else {
        plainValue = f.value;
      }

      await _db.insertField(
        id: IdGenerator.newId(),
        recordId: id,
        label: f.label,
        fieldType: f.fieldType,
        isSecret: f.isSecret,
        valuePlain: plainValue,
        valueEnc: encValue,
        position: i,
      );
    }

    return domain.VaultRecord(
      id: id,
      folderId: folderId,
      type: type,
      title: title,
      username: username,
      email: email,
      url: url,
      description: description,
      sortKey: sortKey,
      createdAt: DateTime.fromMillisecondsSinceEpoch(now),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(now),
      lastAccessedAt: DateTime.fromMillisecondsSinceEpoch(now),
    );
  }

  Future<void> deleteRecord(String id) => _db.softDeleteRecord(id);

  Future<void> toggleFavorite(String id, bool isFavorite) =>
      _db.toggleFavorite(id, isFavorite);

  Future<List<domain.RecordField>> getFieldsForRecord(
      String recordId) async {
    final rows = await _db.getFieldsForRecord(recordId);
    final result = <domain.RecordField>[];
    for (final row in rows) {
      String? decrypted;
      if (row.isSecret && row.valueEnc != null) {
        try {
          decrypted = await _crypto.decryptField(row.valueEnc!);
        } catch (_) {
          decrypted = '[decryption failed]';
        }
      }
      result.add(domain.RecordField(
        id: row.id,
        recordId: row.recordId,
        label: row.label,
        fieldType: domain.FieldType.values.firstWhere(
          (e) => e.name == row.fieldType,
          orElse: () => domain.FieldType.text,
        ),
        isSecret: row.isSecret,
        valuePlain: row.valuePlain,
        valueEnc: row.valueEnc,
        position: row.position,
        decryptedValue: decrypted,
      ));
    }
    return result;
  }

  Future<int> countRecords(String vaultId) => _db.countRecords(vaultId);

  Future<int> countFavorites(String vaultId) => _db.countFavorites(vaultId);

  Future<List<domain.VaultRecord>> searchRecords(
      String vaultId, String query) async {
    final rows = await _db.searchRecords(vaultId, query);
    return rows.map(_toDomain).toList();
  }

  domain.VaultRecord _toDomain(RecordRow row) {
    return domain.VaultRecord(
      id: row.id,
      folderId: row.folderId,
      templateId: row.templateId,
      type: row.type,
      title: row.title,
      username: row.username,
      email: row.email,
      url: row.url,
      description: row.description,
      isFavorite: row.isFavorite,
      sortKey: row.sortKey,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt),
      lastAccessedAt:
          DateTime.fromMillisecondsSinceEpoch(row.lastAccessedAt),
      passwordChangedAt: row.passwordChangedAt != null
          ? DateTime.fromMillisecondsSinceEpoch(row.passwordChangedAt!)
          : null,
      expiresAt: row.expiresAt != null
          ? DateTime.fromMillisecondsSinceEpoch(row.expiresAt!)
          : null,
      deletedAt: row.deletedAt != null
          ? DateTime.fromMillisecondsSinceEpoch(row.deletedAt!)
          : null,
    );
  }
}
