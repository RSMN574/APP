import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taiwantong_maps/taiwantong_maps.dart';

import '../../../../const/regular_class.dart';
import '../../../../core/widgets/map/app_map_view.dart';

/// 首頁地圖：YouBike 站點以 [AppMapView.clusteredMarkers] 聚合顯示。
class HomeMap extends StatelessWidget {
  final ValueNotifier<double> sheetExtent;
  final ValueChanged<TaiwantongMapController> onMapCreated;
  final LatLng initialPosition;

  const HomeMap({
    super.key,
    required this.sheetExtent,
    required this.onMapCreated,
    required this.initialPosition,
  });

  @override
  Widget build(BuildContext context) {
    final markers =
        context.select<MarkerProvider, Set<Marker>>((p) => p.markers);
    return AppMapView(
      onMapCreated: onMapCreated,
      initialCameraPosition:
          CameraPosition(target: initialPosition, zoom: 15.0),
      clusteredMarkers: markers,
      // 右下角會被底部面板蓋住：首頁在面板上方另外放 MapAttribution。
      showAttribution: false,
    );
  }
}
