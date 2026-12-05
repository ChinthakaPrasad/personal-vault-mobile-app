import 'dart:io';
import 'package:drift/native.dart';
import 'package:drift/drift.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:personal_vault/core/constants/app_constants.dart';

DatabaseConnection connect() {
  return DatabaseConnection.delayed(
    Future(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, AppConstants.databaseName));
      return NativeDatabase.createInBackground(file);
    }),
  );
}
