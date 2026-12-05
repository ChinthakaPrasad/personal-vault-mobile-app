import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_vault/core/database/app_database.dart';
import 'package:personal_vault/core/database/connection/connection.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase(connect());
  ref.onDispose(() => db.close());
  return db;
});
