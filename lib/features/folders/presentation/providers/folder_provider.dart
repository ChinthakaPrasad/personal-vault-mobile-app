import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_vault/core/providers/repository_providers.dart';
import 'package:personal_vault/features/folders/domain/entities/folder.dart';

final foldersProvider = FutureProvider.family<List<Folder>, ({String vaultId, String? parentId})>(
  (ref, params) async {
    final repo = ref.watch(folderRepositoryProvider);
    return repo.getChildren(params.vaultId, params.parentId);
  },
);

final folderCountProvider = FutureProvider.family<int, String>(
  (ref, vaultId) async {
    final repo = ref.watch(folderRepositoryProvider);
    return repo.countFolders(vaultId);
  },
);
