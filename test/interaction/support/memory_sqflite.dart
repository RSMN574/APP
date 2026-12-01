// 主機端 sqflite：真正的 SQLite（FFI），但每個資料庫路徑對應一個記憶體資料庫。
//
// flutter test 的 testWidgets 在 fake async 中執行，檔案型資料庫的非同步 I/O
// 永遠不會完成；記憶體資料庫沒有檔案 I/O，SQL 語意（交易、索引、查詢）仍完整。
// 以 sqflite 自己的 buildDatabaseFactory 包裝 FFI 的方法處理器：
//   openDatabase  → path 改為 ':memory:'（singleInstance 關閉，避免不同路徑共用同一個記憶體庫；
//                   同一路徑的重複開啟由 sqflite 上層依原路徑去重）
//   databaseExists／deleteDatabase／getDatabasesPath → 不碰檔案系統
import 'package:sqflite_common/sqlite_api.dart';
// ignore: implementation_imports
import 'package:sqflite_common/src/mixin/factory.dart' show buildDatabaseFactory, SqfliteInvokeHandler;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

DatabaseFactory createMemorySqfliteFactory() {
  sqfliteFfiInit();
  final ffi = databaseFactoryFfiNoIsolate as SqfliteInvokeHandler;
  final opened = <String>{};
  const dir = '/tmp/taiwan_pass_test/databases';
  return buildDatabaseFactory(
    tag: 'memory',
    invokeMethod: (String method, [Object? arguments]) async {
      final args = arguments is Map ? Map<String, Object?>.from(arguments) : null;
      final path = args?['path'] as String?;
      switch (method) {
        case 'getDatabasesPath':
          return dir;
        case 'databaseExists':
          return opened.contains(path);
        case 'deleteDatabase':
          opened.remove(path);
          return null;
        case 'openDatabase':
          if (path != null) opened.add(path);
          return ffi.invokeMethod<Object?>(method, {
            ...?args,
            'path': inMemoryDatabasePath,
            'singleInstance': false,
          });
      }
      return ffi.invokeMethod<Object?>(method, arguments);
    },
  );
}
