import 'dart:typed_data';

enum FieldType { text, secret, url, email, number, date, toggle }

class RecordField {
  final String id;
  final String recordId;
  final String label;
  final FieldType fieldType;
  final bool isSecret;
  final String? valuePlain;
  final Uint8List? valueEnc;
  final int position;

  /// Decrypted value — populated at runtime, never persisted.
  final String? decryptedValue;

  const RecordField({
    required this.id,
    required this.recordId,
    required this.label,
    required this.fieldType,
    required this.isSecret,
    this.valuePlain,
    this.valueEnc,
    required this.position,
    this.decryptedValue,
  });

  String? get displayValue => isSecret ? decryptedValue : valuePlain;

  RecordField copyWith({
    String? label,
    FieldType? fieldType,
    bool? isSecret,
    String? valuePlain,
    Uint8List? valueEnc,
    int? position,
    String? decryptedValue,
  }) {
    return RecordField(
      id: id,
      recordId: recordId,
      label: label ?? this.label,
      fieldType: fieldType ?? this.fieldType,
      isSecret: isSecret ?? this.isSecret,
      valuePlain: valuePlain ?? this.valuePlain,
      valueEnc: valueEnc ?? this.valueEnc,
      position: position ?? this.position,
      decryptedValue: decryptedValue ?? this.decryptedValue,
    );
  }
}
