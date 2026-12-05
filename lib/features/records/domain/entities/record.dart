class VaultRecord {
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
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastAccessedAt;
  final DateTime? passwordChangedAt;
  final DateTime? expiresAt;
  final DateTime? deletedAt;

  const VaultRecord({
    required this.id,
    required this.folderId,
    this.templateId,
    required this.type,
    required this.title,
    this.username,
    this.email,
    this.url,
    this.description,
    this.isFavorite = false,
    required this.sortKey,
    required this.createdAt,
    required this.updatedAt,
    required this.lastAccessedAt,
    this.passwordChangedAt,
    this.expiresAt,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;
  bool get isExpired =>
      expiresAt != null && expiresAt!.isBefore(DateTime.now());

  VaultRecord copyWith({
    String? folderId,
    String? templateId,
    String? type,
    String? title,
    String? username,
    String? email,
    String? url,
    String? description,
    bool? isFavorite,
    String? sortKey,
    DateTime? updatedAt,
    DateTime? lastAccessedAt,
    DateTime? passwordChangedAt,
    DateTime? expiresAt,
    DateTime? deletedAt,
  }) {
    return VaultRecord(
      id: id,
      folderId: folderId ?? this.folderId,
      templateId: templateId ?? this.templateId,
      type: type ?? this.type,
      title: title ?? this.title,
      username: username ?? this.username,
      email: email ?? this.email,
      url: url ?? this.url,
      description: description ?? this.description,
      isFavorite: isFavorite ?? this.isFavorite,
      sortKey: sortKey ?? this.sortKey,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
      passwordChangedAt: passwordChangedAt ?? this.passwordChangedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
