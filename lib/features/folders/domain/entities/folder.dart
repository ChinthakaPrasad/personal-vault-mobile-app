class Folder {
  final String id;
  final String vaultId;
  final String? parentId;
  final String name;
  final String? description;
  final String icon;
  final String color;
  final String sortKey;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const Folder({
    required this.id,
    required this.vaultId,
    this.parentId,
    required this.name,
    this.description,
    this.icon = 'folder',
    this.color = '#4F46E5',
    required this.sortKey,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;
  bool get isRoot => parentId == null;

  Folder copyWith({
    String? parentId,
    String? name,
    String? description,
    String? icon,
    String? color,
    String? sortKey,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return Folder(
      id: id,
      vaultId: vaultId,
      parentId: parentId ?? this.parentId,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      sortKey: sortKey ?? this.sortKey,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
