import '../model/on_street_parking.dart';
import '../services/parking_tdx_service.dart';

/// 停車場資料入口：依縣市向 TDX 取得路外停車場與即時剩餘車位。
///
/// 先前靜態資料來自後端 MySQL（只有臺中、桃園兩個縣市的資料表）；改為直接使用
/// TDX 後，涵蓋新北以外的 21 縣市（見 `TaiwanCity` 的 [CityTransportType.parking]）。
class ParkingRepository {
  const ParkingRepository({ParkingTdxService Function()? service})
      : _service = service;

  final ParkingTdxService Function()? _service;

  ParkingTdxService get _tdx => (_service ?? ParkingTdxService.new)();

  /// 即時剩餘車位（縣市＋臺鐵＋高鐵車站）。縣市沒有即時資料時為空清單；全部失敗時拋出。
  Future<List<dynamic>> liveStatus(String tdxCity) =>
      _tdx.availability(tdxCity);

  /// 該縣市的路外停車場（含位於該縣市的臺鐵、高鐵車站停車場）。失敗時拋出。
  Future<List<Map<String, dynamic>>> offStreetCarParks(String tdxCity) =>
      _tdx.carParks(tdxCity);

  /// 路邊停車路段（縣市沒有提供時為空清單）。失敗時拋出。
  Future<List<OnStreetSegment>> onStreetSegments(String tdxCity) =>
      _tdx.onStreetSegments(tdxCity);

  /// 路邊停車即時空位（縣市沒有即時資料時為空清單）。失敗時拋出。
  Future<List<OnStreetAvailability>> onStreetAvailability(String tdxCity) =>
      _tdx.onStreetAvailability(tdxCity);
}
