import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// The browser has no sqflite plugin. This runs SQLite as WebAssembly and keeps
/// the data in the visitor's own browser. Needs `sqlite3.wasm` and
/// `sqflite_sw.js` in `web/`.
void configureDatabaseFactory() {
  databaseFactory = databaseFactoryFfiWeb;
}
