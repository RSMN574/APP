import 'dart:io';

import 'package:com.rsmn574.app/database/sql/favorite_feature.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'favorites.db');
    if (File(path).existsSync()) File(path).deleteSync();

    // 模擬已安裝舊版（v4）的使用者：已有收藏站牌，沒有 FavoritesStation 表。
    final old = await openDatabase(path, version: 4, onCreate: (db, _) async {
      await db.execute(
          'CREATE TABLE FavoritesRoute (id INTEGER PRIMARY KEY, routeUID TEXT, city TEXT, created_at INTEGER)');
      await db.execute(
          'CREATE TABLE FavoritesStop (id INTEGER PRIMARY KEY AUTOINCREMENT, stopName TEXT NOT NULL, city TEXT NOT NULL, routeID TEXT, routeName TEXT, created_at INTEGER)');
      await db.insert('FavoritesStop',
          {'stopName': '臺中二中', 'city': 'Taichung', 'created_at': 100});
    });
    await old.close();
  });

  tearDownAll(() async {
    await FavoriteService().close();
    if (File(path).existsSync()) File(path).deleteSync();
  });

  test('v4 → v5 升級：保留既有收藏站牌，新增車站收藏表', () async {
    final stops = await FavoriteService().getFavoriteStops();
    expect(stops.single['stopName'], '臺中二中');
    expect(await FavoriteService().getFavoriteStations(), isEmpty);
  });

  test('收藏車站：新增、重複新增不重複、移除；每次變動都通知小工具', () async {
    final service = FavoriteService();
    final before = FavoriteService.stopChanges.value;

    await service.addFavoriteStation(
        mode: 'metro',
        stationId: 'G-BL12',
        nameZh: '台北車站',
        nameEn: 'Taipei Main');
    await service.addFavoriteStation(
        mode: 'metro', stationId: 'G-BL12', nameZh: '台北車站');
    await service.addFavoriteStation(
        mode: 'tra', stationId: '1000', nameZh: '臺北');

    final stations = await service.getFavoriteStations();
    expect(stations.map((s) => '${s['mode']}:${s['stationId']}'),
        unorderedEquals(['metro:G-BL12', 'tra:1000']));
    expect(stations.firstWhere((s) => s['mode'] == 'metro')['nameEn'],
        'Taipei Main');
    expect(await service.isStationFavorite('tra', '1000'), isTrue);
    expect(await service.isStationFavorite('metro', '1000'), isFalse,
        reason: '同 ID 不同交通工具視為不同站');
    expect(FavoriteService.stopChanges.value, greaterThan(before));

    final beforeRemove = FavoriteService.stopChanges.value;
    await service.removeFavoriteStation('tra', '1000');
    expect(await service.isStationFavorite('tra', '1000'), isFalse);
    expect(FavoriteService.stopChanges.value, beforeRemove + 1);

    final beforeNoop = FavoriteService.stopChanges.value;
    await service.removeFavoriteStation('tra', 'missing');
    expect(FavoriteService.stopChanges.value, beforeNoop, reason: '沒有刪到資料就不通知');
  });
}
