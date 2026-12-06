import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_vault/core/providers/database_provider.dart';
import 'package:personal_vault/core/providers/crypto_provider.dart';
import 'package:personal_vault/features/vault/data/repositories/vault_repository.dart';
import 'package:personal_vault/features/folders/data/repositories/folder_repository.dart';
import 'package:personal_vault/features/records/data/repositories/record_repository.dart';
import 'package:personal_vault/features/records/data/repositories/attachment_repository.dart';

final vaultRepositoryProvider = Provider<VaultRepository>((ref) {
  return VaultRepository(ref.watch(databaseProvider));
});

final folderRepositoryProvider = Provider<FolderRepository>((ref) {
  return FolderRepository(ref.watch(databaseProvider));
});

final recordRepositoryProvider = Provider<RecordRepository>((ref) {
  return RecordRepository(
    ref.watch(databaseProvider),
    ref.watch(cryptoEngineProvider),
  );
});

final attachmentRepositoryProvider = Provider<AttachmentRepository>((ref) {
  return AttachmentRepository(
    ref.watch(databaseProvider),
    ref.watch(cryptoEngineProvider),
  );
});
