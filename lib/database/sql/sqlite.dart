import 'dart:async';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'notifications.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE notifications(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, description TEXT, time TEXT)',
        );
      },
    );
  }

  static final StreamController<void> _changes =
      StreamController<void>.broadcast();

  /// 本 isolate 寫入通知後發出事件，讓已開啟的訊息頁即時刷新。
  /// 背景 isolate（FCM 背景 handler）的寫入不會經過這裡，由回前景時重新讀取補上。
  static Stream<void> get changes => _changes.stream;

  Future<void> insertNotification(Map<String, String> notification) async {
    final db = await database;
    await db.insert('notifications', notification);
    _changes.add(null);
  }

  /// 最新的通知在最前面。
  Future<List<Map<String, dynamic>>> getNotifications() async {
    final db = await database;
    return await db.query('notifications', orderBy: 'id DESC');
  }
}
