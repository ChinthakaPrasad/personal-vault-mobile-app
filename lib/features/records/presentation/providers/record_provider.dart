import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_vault/core/providers/repository_providers.dart';
import 'package:personal_vault/features/records/domain/entities/record.dart';
import 'package:personal_vault/features/records/domain/entities/record_field.dart';
import 'package:personal_vault/features/records/domain/entities/attachment.dart';

final recordsInFolderProvider =
    FutureProvider.family<List<VaultRecord>, String>(
  (ref, folderId) async {
    final repo = ref.watch(recordRepositoryProvider);
    return repo.getRecordsInFolder(folderId);
  },
);

final recentRecordsProvider =
    FutureProvider.family<List<VaultRecord>, String>(
  (ref, vaultId) async {
    final repo = ref.watch(recordRepositoryProvider);
    return repo.getRecent(vaultId);
  },
);

final favoriteRecordsProvider =
    FutureProvider.family<List<VaultRecord>, String>(
  (ref, vaultId) async {
    final repo = ref.watch(recordRepositoryProvider);
    return repo.getFavorites(vaultId);
  },
);

final recordFieldsProvider =
    FutureProvider.family<List<RecordField>, String>(
  (ref, recordId) async {
    final repo = ref.watch(recordRepositoryProvider);
    return repo.getFieldsForRecord(recordId);
  },
);

final recordCountProvider = FutureProvider.family<int, String>(
  (ref, vaultId) async {
    final repo = ref.watch(recordRepositoryProvider);
    return repo.countRecords(vaultId);
  },
);

final favoriteCountProvider = FutureProvider.family<int, String>(
  (ref, vaultId) async {
    final repo = ref.watch(recordRepositoryProvider);
    return repo.countFavorites(vaultId);
  },
);

final searchResultsProvider =
    FutureProvider.family<List<VaultRecord>, ({String vaultId, String query})>(
  (ref, params) async {
    final repo = ref.watch(recordRepositoryProvider);
    return repo.searchRecords(params.vaultId, params.query);
  },
);

final attachmentsProvider =
    FutureProvider.family<List<Attachment>, String>(
  (ref, recordId) async {
    final repo = ref.watch(attachmentRepositoryProvider);
    return repo.getAttachmentsForRecord(recordId);
  },
);
