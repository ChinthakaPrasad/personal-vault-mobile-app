import 'package:drift/wasm.dart';
import 'package:drift/drift.dart';

DatabaseConnection connect() {
  return DatabaseConnection.delayed(
    Future(() async {
      final db = await WasmDatabase.open(
        databaseName: 'vault_db',
        sqlite3Uri: Uri.parse('sqlite3.wasm'),
        driftWorkerUri: Uri.parse('drift_worker.js'),
      );
      return db.resolvedExecutor;
    }),
  );
}
