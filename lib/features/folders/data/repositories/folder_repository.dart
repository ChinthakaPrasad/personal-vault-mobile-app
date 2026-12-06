import 'package:personal_vault/core/database/app_database.dart';
import 'package:personal_vault/core/security/id_generator.dart';
import 'package:personal_vault/features/folders/domain/entities/folder.dart'
    as domain;

class FolderRepository {
  final AppDatabase _db;

  FolderRepository(this._db);

  Future<List<domain.Folder>> getChildren(
      String vaultId, String? parentId) async {
    final rows = await _db.getFolders(vaultId, parentId);
    return rows.map(_toDomain).toList();
  }

  Future<domain.Folder?> getFolderById(String id) async {
    final row = await _db.getFolderById(id);
    return row == null ? null : _toDomain(row);
  }

  Future<domain.Folder> createFolder({
    required String vaultId,
    String? parentId,
    required String name,
    String? description,
    String icon = 'folder',
    String color = '#4F46E5',
  }) async {
    final id = IdGenerator.newId();
    final now = DateTime.now().millisecondsSinceEpoch;
    final sortKey = now.toRadixString(36);

    await _db.insertFolder(
      id: id,
      vaultId: vaultId,
      parentId: parentId,
      name: name,
      description: description,
      icon: icon,
      color: color,
      sortKey: sortKey,
      createdAt: now,
      updatedAt: now,
    );

    return domain.Folder(
      id: id,
      vaultId: vaultId,
      parentId: parentId,
      name: name,
      description: description,
      icon: icon,
      color: color,
      sortKey: sortKey,
      createdAt: DateTime.fromMillisecondsSinceEpoch(now),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(now),
    );
  }

  Future<void> renameFolder({
    required String id,
    required String name,
    String? description,
    String? icon,
    String? color,
  }) async {
    await _db.updateFolder(
      id: id,
      name: name,
      description: description,
      icon: icon,
      color: color,
    );
  }

  Future<void> moveFolder(String id, String? newParentId) async {
    await _db.moveFolder(id, newParentId);
  }

  Future<List<domain.Folder>> getAllFolders(String vaultId) async {
    final rows = await _db.getAllFolders(vaultId);
    return rows.map(_toDomain).toList();
  }

  Future<void> deleteFolder(String id) => _db.softDeleteFolder(id);

  Future<int> countFolders(String vaultId) => _db.countFolders(vaultId);

  domain.Folder _toDomain(FolderRow row) {
    return domain.Folder(
      id: row.id,
      vaultId: row.vaultId,
      parentId: row.parentId,
      name: row.name,
      description: row.description,
      icon: row.icon,
      color: row.color,
      sortKey: row.sortKey,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt),
      deletedAt: row.deletedAt != null
          ? DateTime.fromMillisecondsSinceEpoch(row.deletedAt!)
          : null,
    );
  }
}
