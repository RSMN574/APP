import '../../../../core/location/geo_distance.dart';
import '../../../../core/location/location_models.dart';

/// 下車提醒的目的地站牌。
class AlightingTarget {
  const AlightingTarget({
    required this.stopName,
    required this.latitude,
    required this.longitude,
    this.routeName = '',
  });

  final String stopName;
  final double latitude;
  final double longitude;

  /// 顯示用（目前搭乘的路線），可為空。
  final String routeName;
}

enum AlightingStatus {
  /// 追蹤中、尚未接近。
  tracking,

  /// 已進入提醒範圍：應通知並停止追蹤。
  arrived,

  /// 追蹤超過上限時間：停止追蹤（不通知）。
  expired,
}

/// 一次定位更新後的結果。
class AlightingUpdate {
  const AlightingUpdate(this.status, {this.distanceMeters});

  final AlightingStatus status;

  /// 這次定位到目的地的直線距離；定位精度太差而略過時為 null。
  final double? distanceMeters;
}

/// 下車提醒的判斷規則。純邏輯：時間由定位資料或呼叫端傳入。
///
/// - 定位精度差於 [maxAccuracyMeters] 的資料不採用（車內、地下道常見大誤差）；
/// - 距離目的地 [triggerMeters] 以內即提醒（市區公車約一站的距離）；
/// - 追蹤超過 [maxDuration] 自動停止，避免忘記取消而一直定位耗電。
class AlightingTracker {
  AlightingTracker({
    required this.target,
    required this.startedAt,
    this.triggerMeters = 400,
    this.maxAccuracyMeters = 150,
    this.maxDuration = const Duration(hours: 2),
  });

  final AlightingTarget target;
  final DateTime startedAt;
  final double triggerMeters;
  final double maxAccuracyMeters;
  final Duration maxDuration;

  AlightingUpdate update(LocationFix fix) {
    if (isExpired(fix.timestamp)) {
      return const AlightingUpdate(AlightingStatus.expired);
    }
    if (fix.accuracyMeters.isNaN || fix.accuracyMeters > maxAccuracyMeters) {
      return const AlightingUpdate(AlightingStatus.tracking);
    }
    final distance = GeoDistance.meters(
      fix.latitude,
      fix.longitude,
      target.latitude,
      target.longitude,
    );
    return AlightingUpdate(
      distance <= triggerMeters
          ? AlightingStatus.arrived
          : AlightingStatus.tracking,
      distanceMeters: distance,
    );
  }

  bool isExpired(DateTime now) => now.difference(startedAt) >= maxDuration;
}
