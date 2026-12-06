import 'dart:typed_data';
import 'package:personal_vault/core/constants/app_constants.dart';
import 'package:personal_vault/core/database/app_database.dart';
import 'package:personal_vault/core/security/id_generator.dart';
import 'package:personal_vault/core/security/vault_crypto_engine.dart';
import 'package:personal_vault/features/records/domain/entities/attachment.dart';

class AttachmentRepository {
  final AppDatabase _db;
  final VaultCryptoEngine _crypto;

  AttachmentRepository(this._db, this._crypto);

  Future<List<Attachment>> getAttachmentsForRecord(String recordId) async {
    final rows = await _db.getAttachmentsForRecord(recordId);
    return rows.map((r) => Attachment(
      id: r.id,
      recordId: r.recordId,
      fileName: r.fileName,
      mimeType: r.mimeType,
      sizeBytes: r.sizeBytes,
      createdAt: DateTime.fromMillisecondsSinceEpoch(r.createdAt),
    )).toList();
  }

  Future<Attachment> addAttachment({
    required String recordId,
    required String fileName,
    required String mimeType,
    required Uint8List data,
  }) async {
    _validateAttachment(fileName, data.length);

    final encrypted = await _crypto.encryptField(
      String.fromCharCodes(data),
    );

    final id = IdGenerator.newId();
    final now = DateTime.now().millisecondsSinceEpoch;

    await _db.insertAttachment(
      id: id,
      recordId: recordId,
      fileName: fileName,
      mimeType: mimeType,
      sizeBytes: data.length,
      dataEnc: encrypted,
      createdAt: now,
    );

    return Attachment(
      id: id,
      recordId: recordId,
      fileName: fileName,
      mimeType: mimeType,
      sizeBytes: data.length,
      createdAt: DateTime.fromMillisecondsSinceEpoch(now),
    );
  }

  Future<Uint8List?> decryptAttachment(String attachmentId) async {
    final row = await _db.getAttachment(attachmentId);
    if (row == null) return null;

    final decrypted = await _crypto.decryptField(row.dataEnc);
    return Uint8List.fromList(decrypted.codeUnits);
  }

  Future<void> deleteAttachment(String id) => _db.deleteAttachment(id);

  Future<int> countForRecord(String recordId) =>
      _db.countAttachmentsForRecord(recordId);

  void _validateAttachment(String fileName, int sizeBytes) {
    if (sizeBytes > AppConstants.maxAttachmentSizeBytes) {
      throw ArgumentError(
        'Attachment too large: ${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB '
        '(max ${AppConstants.maxAttachmentSizeBytes ~/ (1024 * 1024)} MB)',
      );
    }

    final ext = fileName.split('.').last.toLowerCase();
    if (!AppConstants.allowedAttachmentExtensions.contains(ext)) {
      throw ArgumentError(
        'File type .$ext is not allowed',
      );
    }
  }
}
