import 'dart:typed_data';

class Vault {
  final String id;
  final String name;
  final int schemaVersion;
  final String kdfAlgorithm;
  final Map<String, dynamic> kdfParams;
  final Uint8List kdfSalt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Vault({
    required this.id,
    required this.name,
    required this.schemaVersion,
    required this.kdfAlgorithm,
    required this.kdfParams,
    required this.kdfSalt,
    required this.createdAt,
    required this.updatedAt,
  });

  Vault copyWith({
    String? name,
    int? schemaVersion,
    Uint8List? kdfSalt,
    Map<String, dynamic>? kdfParams,
    DateTime? updatedAt,
  }) {
    return Vault(
      id: id,
      name: name ?? this.name,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      kdfAlgorithm: kdfAlgorithm,
      kdfParams: kdfParams ?? this.kdfParams,
      kdfSalt: kdfSalt ?? this.kdfSalt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
