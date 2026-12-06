import 'package:drift/wasm.dart';
import 'package:drift/drift.dart';
import 'package:sqlite3/wasm.dart';

DatabaseConnection connect() {
  return DatabaseConnection.delayed(
    Future(() async {
      final sqlite3 = await WasmSqlite3.loadFromUrl(
        Uri.parse('sqlite3.wasm'),
      );
      sqlite3.registerVirtualFileSystem(
        InMemoryFileSystem(),
        makeDefault: true,
      );
      return DatabaseConnection(WasmDatabase.inMemory(sqlite3));
    }),
  );
}
