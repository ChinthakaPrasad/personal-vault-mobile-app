import 'dart:typed_data';

/// The serializable backup envelope.
class VaultBackup {
  final int version;
  final int createdAt;
  final String vaultName;
  final List<BackupFolder> folders;
  final List<BackupRecord> records;
  final List<BackupRecordField> fields;
  final List<BackupAttachment> attachments;

  const VaultBackup({
    required this.version,
    required this.createdAt,
    required this.vaultName,
    required this.folders,
    required this.records,
    required this.fields,
    required this.attachments,
  });

  Map<String, dynamic> toJson() => {
        'version': version,
        'createdAt': createdAt,
        'vaultName': vaultName,
        'folders': folders.map((f) => f.toJson()).toList(),
        'records': records.map((r) => r.toJson()).toList(),
        'fields': fields.map((f) => f.toJson()).toList(),
        'attachments': attachments.map((a) => a.toJson()).toList(),
      };

  factory VaultBackup.fromJson(Map<String, dynamic> json) {
    return VaultBackup(
      version: json['version'] as int,
      createdAt: json['createdAt'] as int,
      vaultName: json['vaultName'] as String,
      folders: (json['folders'] as List)
          .map((e) => BackupFolder.fromJson(e as Map<String, dynamic>))
          .toList(),
      records: (json['records'] as List)
          .map((e) => BackupRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
      fields: (json['fields'] as List)
          .map((e) => BackupRecordField.fromJson(e as Map<String, dynamic>))
          .toList(),
      attachments: (json['attachments'] as List)
          .map((e) => BackupAttachment.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class BackupFolder {
  final String id;
  final String? parentId;
  final String name;
  final String? description;
  final String icon;
  final String color;
  final String sortKey;
  final int createdAt;
  final int updatedAt;

  const BackupFolder({
    required this.id,
    this.parentId,
    required this.name,
    this.description,
    required this.icon,
    required this.color,
    required this.sortKey,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        if (parentId != null) 'parentId': parentId,
        'name': name,
        if (description != null) 'description': description,
        'icon': icon,
        'color': color,
        'sortKey': sortKey,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory BackupFolder.fromJson(Map<String, dynamic> json) {
    return BackupFolder(
      id: json['id'] as String,
      parentId: json['parentId'] as String?,
      name: json['name'] as String,
      description: json['description'] as String?,
      icon: json['icon'] as String,
      color: json['color'] as String,
      sortKey: json['sortKey'] as String,
      createdAt: json['createdAt'] as int,
      updatedAt: json['updatedAt'] as int,
    );
  }
}

class BackupRecord {
  final String id;
  final String folderId;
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

  const BackupRecord({
    required this.id,
    required this.folderId,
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
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'folderId': folderId,
        'type': type,
        'title': title,
        if (username != null) 'username': username,
        if (email != null) 'email': email,
        if (url != null) 'url': url,
        if (description != null) 'description': description,
        'isFavorite': isFavorite,
        'sortKey': sortKey,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'lastAccessedAt': lastAccessedAt,
        if (passwordChangedAt != null) 'passwordChangedAt': passwordChangedAt,
        if (expiresAt != null) 'expiresAt': expiresAt,
      };

  factory BackupRecord.fromJson(Map<String, dynamic> json) {
    return BackupRecord(
      id: json['id'] as String,
      folderId: json['folderId'] as String,
      type: json['type'] as String,
      title: json['title'] as String,
      username: json['username'] as String?,
      email: json['email'] as String?,
      url: json['url'] as String?,
      description: json['description'] as String?,
      isFavorite: json['isFavorite'] as bool? ?? false,
      sortKey: json['sortKey'] as String,
      createdAt: json['createdAt'] as int,
      updatedAt: json['updatedAt'] as int,
      lastAccessedAt: json['lastAccessedAt'] as int,
      passwordChangedAt: json['passwordChangedAt'] as int?,
      expiresAt: json['expiresAt'] as int?,
    );
  }
}

class BackupRecordField {
  final String id;
  final String recordId;
  final String label;
  final String fieldType;
  final bool isSecret;
  final String? valuePlain;
  final String? valueDecrypted;
  final int position;

  const BackupRecordField({
    required this.id,
    required this.recordId,
    required this.label,
    required this.fieldType,
    required this.isSecret,
    this.valuePlain,
    this.valueDecrypted,
    required this.position,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'recordId': recordId,
        'label': label,
        'fieldType': fieldType,
        'isSecret': isSecret,
        if (valuePlain != null) 'valuePlain': valuePlain,
        if (valueDecrypted != null) 'valueDecrypted': valueDecrypted,
        'position': position,
      };

  factory BackupRecordField.fromJson(Map<String, dynamic> json) {
    return BackupRecordField(
      id: json['id'] as String,
      recordId: json['recordId'] as String,
      label: json['label'] as String,
      fieldType: json['fieldType'] as String,
      isSecret: json['isSecret'] as bool? ?? false,
      valuePlain: json['valuePlain'] as String?,
      valueDecrypted: json['valueDecrypted'] as String?,
      position: json['position'] as int,
    );
  }
}

class BackupAttachment {
  final String id;
  final String recordId;
  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final String dataBase64;
  final String? thumbnailBase64;
  final int createdAt;

  const BackupAttachment({
    required this.id,
    required this.recordId,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.dataBase64,
    this.thumbnailBase64,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'recordId': recordId,
        'fileName': fileName,
        'mimeType': mimeType,
        'sizeBytes': sizeBytes,
        'dataBase64': dataBase64,
        if (thumbnailBase64 != null) 'thumbnailBase64': thumbnailBase64,
        'createdAt': createdAt,
      };

  factory BackupAttachment.fromJson(Map<String, dynamic> json) {
    return BackupAttachment(
      id: json['id'] as String,
      recordId: json['recordId'] as String,
      fileName: json['fileName'] as String,
      mimeType: json['mimeType'] as String,
      sizeBytes: json['sizeBytes'] as int,
      dataBase64: json['dataBase64'] as String,
      thumbnailBase64: json['thumbnailBase64'] as String?,
      createdAt: json['createdAt'] as int,
    );
  }
}

/// Header prepended to the encrypted backup file.
class BackupFileHeader {
  static const String magic = 'PVAULT';
  static const int currentVersion = 1;

  final int version;
  final Uint8List salt;

  const BackupFileHeader({
    required this.version,
    required this.salt,
  });
}
