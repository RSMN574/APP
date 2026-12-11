// lib/database/bootstrap_service.dart
import 'dart:convert';

import 'package:com.rsmn574.app/database/sql/app_database.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../core/config/app_config.dart';
import 'package:com.rsmn574.app/models/bus_route.dart';
import '../core/error/app_error_handler.dart';
import 'meta_db.dart';
import 'rail_station_store.dart';
import 'package:com.rsmn574.app/core/logging/dev_log.dart';

class BootstrapService {
  BootstrapService._();
  static final BootstrapService instance = BootstrapService._();

  static const _baseUrl = AppConfig.serviceUrl;
  static const _etagKey = 'bootstrap_etag';
  static const _timeout = Duration(seconds: 20);

  /// DB 內容變動時 +1；UI 監聽此值即可在 bootstrap 完成後重查。
  final ValueNotifier<int> dbVersion = ValueNotifier<int>(0);

  /// App 啟動時呼叫；city 預設 all（全量）。
  ///
  /// 同時下載公車路線與臺鐵／高鐵車站到 SQLite（都帶 ETag，未變更時伺服器回 304）。
  /// 啟動預載的失敗只記錄、不拋出：畫面讀不到本地資料時會自行即時下載並顯示錯誤。
  Future<void> ensureLoaded({String city = 'all'}) async {
    await Future.wait([
      _loadBusRoutes(city),
      for (final operator in RailStationStore.operators)
        _syncRailStations(operator),
    ]);
  }

  Future<void> _syncRailStations(String operator) async {
    try {
      final changed = await RailStationStore.instance.sync(operator);
      debugPrint('[bootstrap] rail $operator ${changed ? '已更新' : '未變更'}');
    } on Exception catch (e) {
      debugPrint('[bootstrap] rail $operator 失敗: '
          '${AppErrorHandler.sanitize('$e')}');
    }
  }

  Future<void> _loadBusRoutes(String city) async {
    devLog('[bootstrap] 開始 city=$city');
    try {
      final etag = await MetaDb.instance.get(_etagKey);
      devLog('[bootstrap] etag=$etag');

      final uri = Uri.parse('$_baseUrl/bootstrap')
          .replace(queryParameters: {'city': city});
      devLog('[bootstrap] url=$uri');

      final resp = await http.get(uri, headers: {
        'Accept': 'application/json',
        if (etag != null && etag.isNotEmpty) 'If-None-Match': etag,
      }).timeout(_timeout);

      devLog('[bootstrap] status=${resp.statusCode}');
      if (resp.statusCode == 304) {
        devLog('[bootstrap] 304 跳過');
        return;
      }
      if (resp.statusCode != 200) {
        throw Exception('status ${resp.statusCode}');
      }

      final data =
          jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      final rawList = (data['busList'] as List?) ?? const [];
      devLog('[bootstrap] raw=${rawList.length}');

      final busList = <BusRoute>[];
      for (final e in rawList) {
        if (e is! Map) continue;
        try {
          busList.add(BusRoute.fromJson(Map<String, dynamic>.from(e)));
        } catch (err) {
          devLog('[bootstrap] parse fail: $err');
        }
      }
      devLog('[bootstrap] parsed=${busList.length}');

      // replaceCity('all') 會先清空整張 bus_route；伺服器回傳空清單或
      // 全部解析失敗時不可覆蓋，否則本地路線快取會被清光。
      if (busList.isEmpty) {
        devLog('[bootstrap] 無有效路線資料，保留本地快取');
        return;
      }

      await BusRouteDb.instance.replaceCity(city, busList);
      devLog('[bootstrap] replaceCity done');

      final newEtag = resp.headers['etag'];
      if (newEtag != null && newEtag.isNotEmpty) {
        await MetaDb.instance.set(_etagKey, newEtag);
        devLog('[bootstrap] etag saved=$newEtag');
      }

      dbVersion.value++;
      devLog('[bootstrap] dbVersion=${dbVersion.value}');
    } catch (e, st) {
      devLog('[bootstrap] 失敗: $e');
      devLog('[bootstrap] stack: $st');
    }
  }

  /// 手動強制同步（下拉刷新用）
  Future<void> sync({String city = 'all'}) async {
    await MetaDb.instance.set(_etagKey, ''); // 讓 If-None-Match 失效
    await ensureLoaded(city: city);
  }
}
