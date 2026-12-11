import 'package:flutter/material.dart';

import 'transit_brand_colors.dart';

/// 交通部件的業者類別：決定預設識別色與圖示。
///
/// 規則（Design System v2.1「交通專用部件」）：
/// - 有官方路線色（捷運線色、公車路線色）時一律由呼叫端傳入，覆蓋 [color]；
/// - 識別色當文字色時一律經 [TransitBrandColors.readableOn]；
/// - 識別色塊上的前景用 `AppColors.onColor`。
enum AppTransitOperator { bus, metro, tra, thsr, youbike }

extension AppTransitOperatorX on AppTransitOperator {
  /// 預設識別色（沒有官方路線色時）。
  Color get color => switch (this) {
        AppTransitOperator.bus => TransitBrandColors.bus,
        AppTransitOperator.metro => TransitBrandColors.metro,
        AppTransitOperator.tra => TransitBrandColors.tra,
        AppTransitOperator.thsr => TransitBrandColors.thsr,
        AppTransitOperator.youbike => TransitBrandColors.youBike,
      };

  IconData get icon => switch (this) {
        AppTransitOperator.bus => Icons.directions_bus_rounded,
        AppTransitOperator.metro => Icons.subway_rounded,
        AppTransitOperator.tra => Icons.train_rounded,
        AppTransitOperator.thsr => Icons.directions_railway_filled_rounded,
        AppTransitOperator.youbike => Icons.pedal_bike_rounded,
      };

  /// [lineColor]（官方路線色）優先，否則用業者預設色。
  Color resolve([Color? lineColor]) => lineColor ?? color;
}
