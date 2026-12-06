import 'dart:typed_data';

class Attachment {
  final String id;
  final String recordId;
  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final Uint8List? decryptedData;
  final DateTime createdAt;

  const Attachment({
    required this.id,
    required this.recordId,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    this.decryptedData,
    required this.createdAt,
  });

  bool get isImage =>
      mimeType.startsWith('image/');

  String get sizeDisplay {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
