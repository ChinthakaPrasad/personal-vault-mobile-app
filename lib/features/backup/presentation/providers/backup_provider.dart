import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_vault/core/providers/crypto_provider.dart';
import 'package:personal_vault/core/providers/database_provider.dart';
import 'package:personal_vault/features/backup/domain/backup_service.dart';

final backupServiceProvider = Provider<BackupService>((ref) {
  final db = ref.watch(databaseProvider);
  final crypto = ref.watch(cryptoEngineProvider);
  return BackupService(db: db, crypto: crypto);
});
