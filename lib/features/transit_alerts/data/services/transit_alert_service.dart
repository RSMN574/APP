import '../../../../database/tdx_api_client.dart';
import 'transit_alert_adapters.dart';

class TransitAlertService {
  TransitAlertService({TdxApiClient? client, String Function()? cityName})
      : client = client ?? TdxApiClient(),
        cityName = cityName ?? _defaultCity;

  final TdxApiClient client;

  /// 公車最新消息、市區道路消息使用的城市（TDX 城市代碼，例如 `Taichung`）。
  final String Function() cityName;

  static String _defaultCity() => 'Taichung';

  List<TransitAlertAdapter> get adapters => <TransitAlertAdapter>[
        BusTransitAlertAdapter(client: client),
        BusNewsTransitAlertAdapter(client: client, cityName: cityName),
        RoadNewsTransitAlertAdapter(client: client, cityName: cityName),
        MetroTransitAlertAdapter(client: client),
        TraTransitAlertAdapter(client: client),
        ThsrTransitAlertAdapter(client: client),
        AviationTransitAlertAdapter(),
        YoubikeTransitAlertAdapter(),
        OtherTransitAlertAdapter(),
      ];
}
