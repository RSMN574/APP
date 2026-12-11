import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import 'package:com.rsmn574.app/models/bus_route.dart';
import 'package:com.rsmn574.app/core/logging/dev_log.dart';

class FavoriteService {
  static final FavoriteService _instance = FavoriteService._internal();

  factory FavoriteService() => _instance;

  FavoriteService._internal();

  /// 收藏站牌或收藏車站（捷運／臺鐵）有新增或移除時遞增（桌面小工具據此重新整理）。
  static final ValueNotifier<int> stopChanges = ValueNotifier<int>(0);

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDatabase();
    return _database!;
  }

  Future<Database> initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'favorites.db');

    return await openDatabase(
      path,
      version: 5,
      onCreate: (db, version) async {
        await _createStationTable(db);
        devLog('Creating FavoritesRoute table');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS FavoritesRoute (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            routeUID TEXT NOT NULL,
            routeID TEXT NOT NULL,
            routeName TEXT NOT NULL,
            routeNameEn TEXT,
            departureStopNameZh TEXT NOT NULL,
            departureStopNameEn TEXT,
            destinationStopNameZh TEXT NOT NULL,
            destinationStopNameEn TEXT,
            city TEXT NOT NULL,
            cityCode TEXT,
            hasSubRoutes INTEGER DEFAULT 0,
            operatorName TEXT,
            ticketPriceDescriptionZh TEXT,
            ticketPriceDescriptionEn TEXT,
            routeMapImageUrl TEXT,
            firstBusTime TEXT,
            lastBusTime TEXT,
            created_at INTEGER DEFAULT (strftime('%s', 'now'))
          )
        ''');

        devLog('Creating FavoritesStop table');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS FavoritesStop (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            stopName TEXT NOT NULL,
            city TEXT NOT NULL,
            routeID TEXT,
            routeName TEXT,
            created_at INTEGER DEFAULT (strftime('%s', 'now'))
          )
        ''');

        // 創建索引以提高查詢速度
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_route_city ON FavoritesRoute(city)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_stop_city ON FavoritesStop(city)
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // v5：捷運／臺鐵收藏車站（桌面小工具「收藏站牌」也會顯示）。
        if (oldVersion < 5) await _createStationTable(db);
        if (oldVersion < 4) {
          // 添加新欄位
          try {
            await db.execute(
                'ALTER TABLE FavoritesRoute ADD COLUMN routeNameEn TEXT');
            await db.execute(
                'ALTER TABLE FavoritesRoute ADD COLUMN departureStopNameEn TEXT');
            await db.execute(
                'ALTER TABLE FavoritesRoute ADD COLUMN destinationStopNameEn TEXT');
            await db
                .execute('ALTER TABLE FavoritesRoute ADD COLUMN cityCode TEXT');
            await db.execute(
                'ALTER TABLE FavoritesRoute ADD COLUMN hasSubRoutes INTEGER DEFAULT 0');
            await db.execute(
                'ALTER TABLE FavoritesRoute ADD COLUMN operatorName TEXT');
            await db.execute(
                'ALTER TABLE FavoritesRoute ADD COLUMN firstBusTime TEXT');
            await db.execute(
                'ALTER TABLE FavoritesRoute ADD COLUMN lastBusTime TEXT');
            await db.execute(
                'ALTER TABLE FavoritesRoute ADD COLUMN created_at INTEGER DEFAULT (strftime("%s", "now"))');

            await db
                .execute('ALTER TABLE FavoritesStop ADD COLUMN routeID TEXT');
            await db
                .execute('ALTER TABLE FavoritesStop ADD COLUMN routeName TEXT');
            await db.execute(
                'ALTER TABLE FavoritesStop ADD COLUMN created_at INTEGER DEFAULT (strftime("%s", "now"))');
          } catch (e) {
            devLog('升級數據庫時出錯: $e');
          }
        }
      },
    );
  }

  // ============ 路線收藏相關方法 ============

  /// 獲取所有收藏的路線
  Future<List<Map<String, dynamic>>> getFavoriteRoutes({String? city}) async {
    final db = await database;

    if (city != null && city.isNotEmpty) {
      return await db.query(
        'FavoritesRoute',
        where: 'city = ?',
        whereArgs: [city],
        orderBy: 'created_at DESC',
      );
    }

    return await db.query(
      'FavoritesRoute',
      orderBy: 'created_at DESC',
    );
  }

  /// 添加路線到收藏
  Future<int> addFavoriteRoute(BusRoute route) async {
    try {
      final db = await database;

      // 檢查是否已存在相同的記錄
      final existing = await db.query(
        'FavoritesRoute',
        where: 'routeUID = ? AND city = ?',
        whereArgs: [route.routeUID, route.city],
      );

      if (existing.isNotEmpty) {
        return -1; // 已存在
      }

      // 插入新記錄
      await db.insert(
        'FavoritesRoute',
        {
          'routeUID': route.routeUID,
          'routeID': route.routeID,
          'routeName': route.routeZh,
          'routeNameEn': route.routeEn,
          'departureStopNameZh': route.departureStopNameZh,
          'departureStopNameEn': route.departureStopNameEn,
          'destinationStopNameZh': route.destinationStopNameZh,
          'destinationStopNameEn': route.destinationStopNameEn,
          'city': route.city,
          'cityCode': route.cityCode,
          'hasSubRoutes': route.hasSubRoutes ? 1 : 0,
          'operatorName': route.operatorName,
          'ticketPriceDescriptionZh': route.ticketPriceDescriptionZh,
          'ticketPriceDescriptionEn': route.ticketPriceDescriptionEn,
          'routeMapImageUrl': route.routeMapImageUrl,
          'firstBusTime': route.firstBusTime,
          'lastBusTime': route.lastBusTime,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      return 100; // 成功
    } catch (e) {
      devLog('添加收藏路線失敗: $e');
      return 200; // 失敗
    }
  }

  /// 從收藏中移除路線
  Future<int> removeFavoriteRoute(String routeUID, String city) async {
    try {
      final db = await database;

      final rowsAffected = await db.delete(
        'FavoritesRoute',
        where: 'routeUID = ? AND city = ?',
        whereArgs: [routeUID, city],
      );

      return rowsAffected > 0 ? 100 : 200;
    } catch (e) {
      devLog('移除收藏路線失敗: $e');
      return 200;
    }
  }

  /// 檢查路線是否已被收藏
  Future<bool> isRouteFavorite(String routeUID, String city) async {
    try {
      final db = await database;
      final result = await db.query(
        'FavoritesRoute',
        where: 'routeUID = ? AND city = ?',
        whereArgs: [routeUID, city],
      );
      return result.isNotEmpty;
    } catch (e) {
      devLog('檢查收藏狀態失敗: $e');
      return false;
    }
  }

  /// 將收藏的路線轉換為 BusRoute 物件
  Future<List<BusRoute>> getFavoriteBusRoutes({String? city}) async {
    final routesData = await getFavoriteRoutes(city: city);
    return routesData.map((data) => _mapToBusRoute(data)).toList();
  }

  BusRoute _mapToBusRoute(Map<String, dynamic> data) {
    return BusRoute(
      routeUID: data['routeUID'] ?? '',
      routeID: data['routeID'] ?? '',
      hasSubRoutes: data['hasSubRoutes'] == 1,
      operators: [], // 從收藏中無法還原完整的 operators
      subRoutes: [
        {
          'FirstBusTime': data['firstBusTime'] ?? '',
          'LastBusTime': data['lastBusTime'] ?? '',
        }
      ],
      routeName: {
        'Zh_tw': data['routeName'] ?? '',
        'En': data['routeNameEn'] ?? '',
      },
      departureStopNameZh: data['departureStopNameZh'] ?? '',
      departureStopNameEn: data['departureStopNameEn'] ?? '',
      destinationStopNameZh: data['destinationStopNameZh'] ?? '',
      destinationStopNameEn: data['destinationStopNameEn'] ?? '',
      ticketPriceDescriptionZh: data['ticketPriceDescriptionZh'],
      ticketPriceDescriptionEn: data['ticketPriceDescriptionEn'],
      routeMapImageUrl: data['routeMapImageUrl'],
      city: data['city'] ?? '',
      cityCode: data['cityCode'] ?? '',
      updateTime: DateTime.now(), // 收藏時不保存更新時間
      versionID: 0,
    );
  }

  // ============ 站牌收藏相關方法 ============

  /// 獲取所有收藏的站牌
  Future<List<Map<String, dynamic>>> getFavoriteStops({String? city}) async {
    final db = await database;

    if (city != null && city.isNotEmpty) {
      return await db.query(
        'FavoritesStop',
        where: 'city = ?',
        whereArgs: [city],
        orderBy: 'created_at DESC',
      );
    }

    return await db.query(
      'FavoritesStop',
      orderBy: 'created_at DESC',
    );
  }

  /// 添加站牌到收藏
  Future<int> addFavoriteStop({
    required String stopName,
    required String city,
    String? routeID,
    String? routeName,
  }) async {
    try {
      final db = await database;

      // 檢查是否已存在
      final existing = await db.query(
        'FavoritesStop',
        where: 'stopName = ? AND city = ?',
        whereArgs: [stopName, city],
      );

      if (existing.isNotEmpty) {
        return -1; // 已存在
      }

      await db.insert(
        'FavoritesStop',
        {
          'stopName': stopName,
          'city': city,
          'routeID': routeID,
          'routeName': routeName,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      stopChanges.value++;
      return 100; // 成功
    } catch (e) {
      devLog('添加收藏站牌失敗: $e');
      return 200; // 失敗
    }
  }

  /// 從收藏中移除站牌
  Future<int> removeFavoriteStop(String stopName, String city) async {
    try {
      final db = await database;

      final rowsAffected = await db.delete(
        'FavoritesStop',
        where: 'stopName = ? AND city = ?',
        whereArgs: [stopName, city],
      );

      if (rowsAffected > 0) stopChanges.value++;
      return rowsAffected > 0 ? 100 : 200;
    } catch (e) {
      devLog('移除收藏站牌失敗: $e');
      return 200;
    }
  }

  /// 檢查站牌是否已被收藏
  Future<bool> isStopFavorite(String stopName, String city) async {
    try {
      final db = await database;
      final result = await db.query(
        'FavoritesStop',
        where: 'stopName = ? AND city = ?',
        whereArgs: [stopName, city],
      );
      return result.isNotEmpty;
    } catch (e) {
      devLog('檢查站牌收藏狀態失敗: $e');
      return false;
    }
  }

  // ============ 通用方法 ============

  /// 獲取所有收藏（路線和站牌）
  Future<Map<String, List<Map<String, dynamic>>>> getAllFavorites(
      {String? city}) async {
    final routes = await getFavoriteRoutes(city: city);
    final stops = await getFavoriteStops(city: city);

    return {
      'routes': routes,
      'stops': stops,
    };
  }

  /// 清除所有收藏
  Future<void> clearAllFavorites() async {
    final db = await database;
    await db.delete('FavoritesRoute');
    await db.delete('FavoritesStop');
    await db.delete('FavoritesStation');
    stopChanges.value++;
  }

  /// 獲取收藏數量
  Future<int> getFavoriteCount() async {
    final db = await database;
    final routeCount = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM FavoritesRoute')) ??
        0;
    final stopCount = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM FavoritesStop')) ??
        0;
    return routeCount + stopCount;
  }

  // ============ 捷運／臺鐵車站收藏 ============

  static Future<void> _createStationTable(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS FavoritesStation (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mode TEXT NOT NULL,
        stationId TEXT NOT NULL,
        nameZh TEXT NOT NULL,
        nameEn TEXT,
        created_at INTEGER DEFAULT (strftime('%s', 'now')),
        UNIQUE(mode, stationId)
      )
    ''');
  }

  /// 收藏的捷運／臺鐵車站，依收藏時間新到舊。
  ///
  /// [mode] 為 `metro`（stationId 是捷運實體站群組 ID）或 `tra`（臺鐵 StationID）。
  Future<List<Map<String, dynamic>>> getFavoriteStations() async {
    final db = await database;
    return db.query('FavoritesStation', orderBy: 'created_at DESC, id DESC');
  }

  Future<bool> isStationFavorite(String mode, String stationId) async {
    final db = await database;
    final rows = await db.query(
      'FavoritesStation',
      where: 'mode = ? AND stationId = ?',
      whereArgs: [mode, stationId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// 加入收藏；已存在時不重複加入。失敗時拋出例外（由呼叫端顯示錯誤）。
  Future<void> addFavoriteStation({
    required String mode,
    required String stationId,
    required String nameZh,
    String? nameEn,
  }) async {
    final db = await database;
    await db.insert(
      'FavoritesStation',
      {
        'mode': mode,
        'stationId': stationId,
        'nameZh': nameZh,
        'nameEn': nameEn,
        'created_at': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    stopChanges.value++;
  }

  Future<void> removeFavoriteStation(String mode, String stationId) async {
    final db = await database;
    final rows = await db.delete(
      'FavoritesStation',
      where: 'mode = ? AND stationId = ?',
      whereArgs: [mode, stationId],
    );
    if (rows > 0) stopChanges.value++;
  }

  /// 關閉數據庫
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}

// 為了向後兼容，保留原類名作為別名
typedef favorite_feature = FavoriteService;
