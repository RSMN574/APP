import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// 讓含收藏按鈕（`FavoriteStationButton` 會讀 favorites.db）的 Widget 測試
/// 使用獨立暫存資料夾裡的 sqflite（ffi），不與其他測試檔共用資料庫檔。
void useTempFavoritesDb() {
  late Directory dir;
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    dir = await Directory.systemTemp.createTemp('favorites_db_test');
    await databaseFactory.setDatabasesPath(dir.path);
  });
  tearDownAll(() {
    try {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    } on FileSystemException {
      // Windows 可能仍鎖著資料庫檔；暫存資料夾留給系統清理。
    }
  });
}
