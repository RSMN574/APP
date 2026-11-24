import 'package:com.rsmn574.app/core/utils/external_link.dart';
import 'package:com.rsmn574.app/core/widgets/app_error_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:com.rsmn574.app/features/airport/data/state/airport_provider.dart';
import 'package:com.rsmn574.app/features/airport/data/model/airport_model.dart';

import '../../../../const/app_colors.dart';
import '../../../../core/widgets/app_custom_bar.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/core/localization/transit_formatters.dart';
import 'package:com.rsmn574.app/core/widgets/app_loading.dart';

final PageController pageController = PageController();

class Plane extends StatefulWidget {
  const Plane({super.key});

  @override
  State<Plane> createState() => _PlaneState();
}

class _PlaneState extends State<Plane> {
  final TextEditingController _flightNumberController = TextEditingController();

  // 每次 build 依目前語言產生（late final 會把第一次的語言快取住）。
  List<String> get tabs => [
        AppLocalizations.of(context)!.text_747,
        AppLocalizations.of(context)!.text_748,
        AppLocalizations.of(context)!.text_749,
        AppLocalizations.of(context)!.text_750,
      ];

  final ValueNotifier<String> _searchQuery = ValueNotifier('');
  int _current = 0;

  // 每次 build 依目前語言產生（late final 會把第一次的語言快取住）。
  List<Map<String, dynamic>> get services => [
        {
          'icon': Icons.local_taxi,
          'label': AppLocalizations.of(context)!.text_751
        },
        {
          'icon': Icons.local_dining,
          'label': AppLocalizations.of(context)!.text_752
        },
        {
          'icon': Icons.restaurant,
          'label': AppLocalizations.of(context)!.text_753
        },
        {
          'icon': Icons.airplane_ticket,
          'label': AppLocalizations.of(context)!.text_754
        },
        {
          'icon': Icons.security,
          'label': AppLocalizations.of(context)!.text_755
        },
        {
          'icon': Icons.luggage,
          'label': AppLocalizations.of(context)!.text_656
        },
      ];

  String selectedAirport = "TPE";

  @override
  void dispose() {
    _flightNumberController.dispose();
    _searchQuery.dispose();
    super.dispose();
  }

  // ==========================================
  // l10n 輔助方法
  // ==========================================
  String _localizedAirportName(AirportData airport) {
    final l10n = AppLocalizations.of(context)!;
    switch (airport.iataCode) {
      case 'TPE':
        return l10n.airport_name_TPE;
      case 'TSA':
        return l10n.airport_name_TSA;
      case 'RMQ':
        return l10n.airport_name_RMQ;
      case 'KHH':
        return l10n.airport_name_KHH;
      case 'TNN':
        return l10n.airport_name_TNN;
      case 'HUN':
        return l10n.airport_name_HUN;
      case 'TTT':
        return l10n.airport_name_TTT;
      case 'CYI':
        return l10n.airport_name_CYI;
      case 'KNH':
        return l10n.airport_name_KNH;
      case 'MZG':
        return l10n.airport_name_MZG;
      case 'MFK':
        return l10n.airport_name_MFK;
      case 'LZN':
        return l10n.airport_name_LZN;
      case 'KYD':
        return l10n.airport_name_KYD;
      case 'GNI':
        return l10n.airport_name_GNI;
      default:
        return airport.name;
    }
  }

  String _localizedAirportNameByCode(String code) {
    final provider = context.read<AirportProvider>();
    final airport = provider.byCode(code);
    if (airport != null) return _localizedAirportName(airport);
    final l10n = AppLocalizations.of(context)!;
    switch (code) {
      case 'TPE':
        return l10n.airport_name_TPE;
      case 'TSA':
        return l10n.airport_name_TSA;
      case 'RMQ':
        return l10n.airport_name_RMQ;
      case 'KHH':
        return l10n.airport_name_KHH;
      case 'TNN':
        return l10n.airport_name_TNN;
      case 'HUN':
        return l10n.airport_name_HUN;
      case 'TTT':
        return l10n.airport_name_TTT;
      case 'CYI':
        return l10n.airport_name_CYI;
      case 'KNH':
        return l10n.airport_name_KNH;
      case 'MZG':
        return l10n.airport_name_MZG;
      case 'MFK':
        return l10n.airport_name_MFK;
      case 'LZN':
        return l10n.airport_name_LZN;
      case 'KYD':
        return l10n.airport_name_KYD;
      case 'GNI':
        return l10n.airport_name_GNI;
      default:
        return code;
    }
  }

  String _localizedAirportText(String value) {
    final l10n = AppLocalizations.of(context)!;
    // 左側中文為機場資料檔的原始值（資料鍵），右側為顯示文字；
    // 每個原始值對應自己的翻譯，不可共用語意不同的 key。
    final map = {
      '機場捷運': l10n.airport_transport_airport_mrt,
      '直達台北車站，約35分鐘': l10n.airport_transport_direct_taipei,
      '客運巴士': l10n.airport_transport_intercity_bus,
      '多條路線通往全台各地': l10n.airport_transport_multiple_routes,
      '計程車': l10n.airport_transport_taxi,
      '24小時排班服務': l10n.airport_transport_taxi_24h,
      '租車服務': l10n.airport_transport_car_rental,
      '各大租車公司進駐': l10n.airport_transport_major_rental,
      '捷運文湖線': l10n.airportTransportWenhuLine,
      '松山機場站，直達市區': l10n.airportTransportSongshanDirect,
      '公車': l10n.airportTransportBus,
      '多線公車可達': l10n.airportTransportBusMultiple,
      '排班服務': l10n.airportTransportTaxiRank,
      '機場外有站點': l10n.airportTransportStopOutside,
      '多線公車可達市區': l10n.airportTransportBusToCity,
      '機場內提供': l10n.airportTransportAvailableInAirport,
      '高雄捷運紅線': l10n.airportTransportKaohsiungRedLine,
      '直達機場站（R4）': l10n.airportTransportKaohsiungR4,
      '客運/計程車': l10n.airportTransportBusOrTaxi,
      '多線可達市區': l10n.airportTransportMultipleToCity,
      '航站提供': l10n.airportTransportAtTerminal,
      '可達台南市區': l10n.airportTransportToTainan,
      '機場外可搭乘': l10n.airportTransportOutsideTerminal,
      '可達花蓮市': l10n.airportTransportToHualien,
      '可達台東市': l10n.airportTransportToTaitung,
      '機場外服務': l10n.airportTransportServiceOutside,
      '可達嘉義市區 / 火車站': l10n.airportTransportToChiayi,
      '鄉內路線可達': l10n.airportTransportLocalRoutes,
      '連接澎湖本島各地': l10n.airportTransportPenghu,
      '機場外可搭': l10n.airportTransportBoardOutside,
      '免稅商店': l10n.airport_service_duty_free,
      '貴賓室': l10n.airport_service_lounge,
      '餐飲服務': l10n.airport_service_dining,
      '免費WiFi': l10n.airport_service_wifi,
      'Wi-Fi': l10n.airport_service_wifi,
      'WiFi': l10n.airport_service_wifi,
      '貨幣兌換': l10n.airport_service_currency_exchange,
      '行李寄存': l10n.airport_service_luggage_storage,
      '祈禱室': l10n.airport_service_prayer_room,
      '育嬰室': l10n.airport_service_nursery,
      '哺乳室': l10n.airport_service_nursing_room,
      '便利商店': l10n.airport_service_convenience_store,
      '觀景台': l10n.airport_service_observation_deck,
      '機場警察': l10n.airport_emergency_airport_police,
      '醫療中心': l10n.airport_emergency_medical_center,
      '遺失物協尋': l10n.airport_emergency_lost_and_found,
      '機場服務台': l10n.airport_emergency_info_desk,
      '醫療協助': l10n.airport_emergency_medical_assistance,
      '警察局': l10n.airport_emergency_police_station,
      '服務中心': l10n.airport_emergency_service_center,
      '醫療站': l10n.airport_emergency_medical_station,
    };
    return map[value] ?? value;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AirportProvider>();
    final colors = context.appColors;

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppCustomBar(
          titleWidget: Text(
            '${_localizedAirportNameByCode(selectedAirport)} ${AppLocalizations.of(context)!.text_762}',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: colors.info,
              letterSpacing: -0.5,
            ),
          ),
          centerTitle: true,
          actions: [
            Container(
              decoration: BoxDecoration(
                color: colors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: null, // 下拉選單自行處理點擊；先前空回呼只有假漣漪
                  child: Container(
                    margin: const EdgeInsets.only(right: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: colors.mutedBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colors.info.withValues(alpha: 0.2),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedAirport,
                        hint: Row(
                          children: [
                            Icon(Icons.location_on_rounded,
                                size: 18, color: colors.info),
                            const SizedBox(width: 8),
                            Text(
                              AppLocalizations.of(context)!.text_221,
                              style: TextStyle(
                                fontSize: 14,
                                color: colors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        icon: Icon(Icons.arrow_drop_down_rounded,
                            size: 22, color: colors.info),
                        dropdownColor: colors.cardBackground,
                        elevation: 8,
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        menuMaxHeight: 300,
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() => selectedAirport = newValue);
                          }
                        },
                        selectedItemBuilder: (BuildContext context) {
                          return _buildAirportDropdownItems(provider)
                              .map<Widget>((DropdownMenuItem<String> item) {
                            return Container(
                              alignment: Alignment.centerLeft,
                              child: Row(
                                children: [
                                  Icon(Icons.location_on_rounded,
                                      size: 16, color: colors.info),
                                  const SizedBox(width: 6),
                                  Text(
                                    _localizedAirportNameByCode(item.value!),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: colors.info,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList();
                        },
                        items: _buildAirportDropdownItems(provider)
                            .map<DropdownMenuItem<String>>(
                                (DropdownMenuItem<String> item) {
                          final isSelected = selectedAirport == item.value;
                          return DropdownMenuItem<String>(
                            value: item.value,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? colors.mutedBackground
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? colors.info
                                          : colors.textHint,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _localizedAirportNameByCode(item.value!),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? colors.info
                                            : colors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(
                                      Icons.check_rounded,
                                      size: 16,
                                      color: colors.info,
                                    ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(100),
            child: Container(
              decoration: BoxDecoration(
                color: colors.cardBackground,
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: _buildTabBar(context),
            ),
          ),
          title: '',
        ),
        body: Container(
          decoration:
              BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor),
          child: Column(
            children: [
              Expanded(child: _buildPageView()),
            ],
          ),
        ),
      ),
    );
  }

  List<DropdownMenuItem<String>> _buildAirportDropdownItems(
      AirportProvider provider) {
    final colors = context.appColors;
    final codes = <String>[
      'TPE',
      'TSA',
      'KHH',
      'RMQ',
      'TNN',
      'HUN',
      'TTT',
      'CYI',
      'KNH',
      'MZG',
      'MFK',
      'LZN',
      'KYD',
      'GNI',
    ];

    return codes.map((code) {
      final isSelected = selectedAirport == code;
      return DropdownMenuItem<String>(
        value: code,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? colors.mutedBackground : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                Icons.flight_takeoff_rounded,
                size: 16,
                color: colors.info.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 8),
              Text(_localizedAirportNameByCode(code)),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _buildTabBar(BuildContext context) {
    final colors = context.appColors;
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: ListView.builder(
        physics: const BouncingScrollPhysics(),
        itemCount: tabs.length,
        scrollDirection: Axis.horizontal,
        itemBuilder: (ctx, index) => _buildTabItem(context, index),
      ),
    );
  }

  Widget _buildTabItem(BuildContext context, int index) {
    final colors = context.appColors;
    final bool isSelected = _current == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: GestureDetector(
        onTap: () {
          setState(() => _current = index);
          pageController.animateToPage(
            _current,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          width: 100,
          height: 76,
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(
                    colors: [colors.info, colors.info.withValues(alpha: 0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : LinearGradient(
                    colors: [colors.cardBackground, colors.mutedBackground],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: colors.info.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: colors.shadow,
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
            border: isSelected
                ? Border.all(
                    color: colors.info.withValues(alpha: 0.2),
                    width: 1.5,
                  )
                : Border.all(color: colors.divider, width: 1),
          ),
          child: Center(
            child: Text(
              tabs[index],
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color:
                    isSelected ? AppColors.onColor(colors.info) : colors.info,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPageView() {
    return PageView.builder(
      itemCount: tabs.length,
      controller: pageController,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        switch (index) {
          case 0:
            return _buildAirportInfoTab();
          case 1:
            return _buildArrivalTab();
          case 2:
            return _buildDepartureTab();
          case 3:
            return _buildSearchTab();
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildArrivalTab() {
    return FutureBuilder<List<dynamic>>(
      future: context.read<AirportProvider>().arrivals(selectedAirport),
      builder: (context, snapshot) {
        return _buildFlightList(snapshot, 'Arrival');
      },
    );
  }

  Widget _buildAirportInfoTab() {
    final provider = context.watch<AirportProvider>();

    if (provider.isLoading) {
      return const AppPageLoading();
    }

    if (provider.error != null) {
      // 統一錯誤畫面：情境文字＋依錯誤代碼決定是否可重試；不顯示原始錯誤內容。
      return AppErrorView(
        error: provider.error!,
        message: AppLocalizations.of(context)!.airport_load_failed,
        onRetry: provider.loadAirports,
      );
    }

    final airport = provider.byCode(selectedAirport) ??
        provider.byCode('TPE') ??
        provider.all.first;

    final airportName = _localizedAirportName(airport);
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(
            icon: Icons.info_outline_rounded,
            title: l10n.airport_overview_title(airportName),
            content: l10n.airport_overview_content(
              airport.iataCode,
              airport.area.toStringAsFixed(0),
              airport.terminals,
              airport.annualPassengers.toString(),
              airport.phone,
            ),
            color: airport.primaryColor,
          ),
          const SizedBox(height: 16),
          _buildTransportationCard(airport),
          const SizedBox(height: 16),
          _buildServicesCard(airport),
          const SizedBox(height: 16),
          _buildEmergencyCard(airport),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
    required Color color,
  }) {
    final colors = context.appColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withValues(alpha: 0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 20, color: AppColors.onColor(color)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  color.withValues(alpha: 0.2),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              content,
              style: TextStyle(
                fontSize: 15,
                height: 1.6,
                color: colors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransportationCard(AirportData airport) {
    final colors = context.appColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        airport.primaryColor,
                        airport.primaryColor.withValues(alpha: 0.8)
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.directions_transit_rounded,
                    size: 20,
                    color: AppColors.onColor(airport.primaryColor),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.text_767,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  airport.primaryColor.withValues(alpha: 0.2),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...airport.transport.map((transport) => Column(
                      children: [
                        _buildTransportItem(
                          _localizedAirportText(transport.title),
                          _localizedAirportText(transport.subtitle),
                          transport.icon,
                          airport.primaryColor,
                        ),
                        if (transport != airport.transport.last)
                          const SizedBox(height: 12),
                      ],
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransportItem(
      String title, String subtitle, IconData icon, Color color) {
    final colors = context.appColors;
    return Material(
      color: Colors.transparent,
      // 純資訊項目：先前 onTap 是空函式（有漣漪、有箭頭卻沒有動作），改為不可點。
      child: InkWell(
        onTap: null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.mutedBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.divider, width: 1),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServicesCard(AirportData airport) {
    final colors = context.appColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        airport.primaryColor,
                        airport.primaryColor.withValues(alpha: 0.8)
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.local_activity_rounded,
                    size: 20,
                    color: AppColors.onColor(airport.primaryColor),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.text_769,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  airport.primaryColor.withValues(alpha: 0.2),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: airport.services
                  .map((service) => _buildServiceChip(
                        _localizedAirportText(service.label),
                        service.icon,
                        airport.primaryColor,
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceChip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyCard(AirportData airport) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        airport.primaryColor,
                        airport.primaryColor.withValues(alpha: 0.8)
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.emergency_rounded,
                    size: 20,
                    color: AppColors.onColor(airport.primaryColor),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.text_770,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  airport.primaryColor.withValues(alpha: 0.2),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...airport.emergencyContacts.entries.map((entry) => Column(
                      children: [
                        _buildEmergencyItem(
                          _localizedAirportText(entry.key),
                          entry.value,
                          Icons.phone_rounded,
                          airport.primaryColor,
                        ),
                        if (entry.key !=
                            airport.emergencyContacts.entries.last.key)
                          const SizedBox(height: 12),
                      ],
                    )),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: airport.primaryColor.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: airport.primaryColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    l10n.airport_emergency_info(airport.phone),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: colors.textPrimary,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyItem(
      String title, String phone, IconData icon, Color color) {
    final colors = context.appColors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        // 先前是空回呼：顯示電話卻無法撥打。改為開啟撥號（失敗時提示）。
        onTap: () => openExternalLink(
          context,
          Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^0-9+#]'), '')),
        ),
        borderRadius: BorderRadius.circular(12),
        splashColor: color.withValues(alpha: 0.1),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.mutedBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.divider, width: 1),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      phone,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.phone_rounded, size: 16, color: color),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDepartureTab() {
    return FutureBuilder<List<dynamic>>(
      future: context.read<AirportProvider>().departures(selectedAirport),
      builder: (context, snapshot) {
        return _buildFlightList(snapshot, 'Departure');
      },
    );
  }

  Widget _buildFlightList(AsyncSnapshot<List<dynamic>> snapshot, String type) {
    final colors = context.appColors;
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const AppPageLoading();
    }
    if (snapshot.hasError) {
      return Center(
        child: Text(
          context.l10n.commonLoadFailed,
          style: TextStyle(color: colors.textPrimary),
        ),
      );
    }
    final flights = snapshot.data ?? [];
    return FlightDashboard(flights: flights, type: type);
  }

  Widget _buildSearchTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildSearchField(),
          const SizedBox(height: 24),
          _buildSearchResults(),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.search_rounded, color: colors.info, size: 20),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  AppLocalizations.of(context)!.text_771,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.info,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.mutedBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colors.info.withValues(alpha: 0.2),
                    ),
                  ),
                  child: TextField(
                    controller: _flightNumberController,
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(context)!.text_772,
                      hintStyle: TextStyle(color: colors.textHint),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                    ),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: colors.textPrimary,
                    ),
                    onSubmitted: (value) => _searchFlight(value),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colors.info, colors.info.withValues(alpha: 0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: colors.info.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _searchFlight(_flightNumberController.text),
                    borderRadius: BorderRadius.circular(12),
                    splashColor:
                        AppColors.onColor(colors.info).withValues(alpha: 0.2),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.search_rounded,
                              size: 18, color: AppColors.onColor(colors.info)),
                          const SizedBox(width: 6),
                          Text(
                            AppLocalizations.of(context)!.text_773,
                            style: TextStyle(
                              color: AppColors.onColor(colors.info),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _searchFlight(String number) {
    if (number.isEmpty) return;
    _searchQuery.value = number.trim();
  }

  Map<String, String> _parseFlightNumber(String input) {
    final cleaned = input.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toUpperCase();
    final match = RegExp(r'^([A-Z]{1,3})(\d{1,4})$').firstMatch(cleaned);
    return {
      'AirlineID': match?.group(1) ?? '',
      'FlightNumber': match?.group(2) ?? cleaned,
    };
  }

  Widget _buildSearchResults() {
    final colors = context.appColors;
    return ValueListenableBuilder<String>(
      valueListenable: _searchQuery,
      builder: (context, input, _) {
        if (input.isEmpty) return _buildEmptySearchState();

        final flightInfo = _parseFlightNumber(input);
        final airlineId = flightInfo['AirlineID']!;
        final flightNumber = flightInfo['FlightNumber']!;
        final formattedFlightNumber =
            airlineId.isNotEmpty ? '$airlineId $flightNumber' : flightNumber;

        if (input != formattedFlightNumber.replaceAll(' ', '')) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(context.l10n
                    .airportFlightNumberFormatted(formattedFlightNumber)),
                backgroundColor: colors.info,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                duration: const Duration(seconds: 2),
              ),
            );
          });
        }

        return FutureBuilder<List<dynamic>>(
          future:
              context.read<AirportProvider>().flight(airlineId, flightNumber),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildLoadingIndicator();
            }
            if (snapshot.hasError) {
              return _buildErrorView(snapshot.error.toString());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return _buildEmptyView();
            }
            return FlightInfoCard(flight: snapshot.data![0]);
          },
        );
      },
    );
  }

  Widget _buildEmptySearchState() {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colors.info.withValues(alpha: 0.1),
                  colors.info.withValues(alpha: 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.airplane_ticket_rounded,
                size: 50, color: colors.info),
          ),
          const SizedBox(height: 24),
          Text(
            AppLocalizations.of(context)!.text_774,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: colors.info,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.text_775,
            style: TextStyle(
              fontSize: 14,
              color: colors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: colors.info.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              context.l10n.airportFlightNumberExample,
              style: TextStyle(
                fontSize: 12,
                color: colors.info,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppInlineLoading(color: colors.info),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.text_776,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colors.info,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(String error) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline_rounded, size: 40, color: colors.danger),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.text_777,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: colors.danger,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: TextStyle(
              fontSize: 14,
              color: colors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView() {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.airline_stops_rounded, size: 40, color: colors.warning),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.text_778,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: colors.warning,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.text_779,
            style: TextStyle(
              fontSize: 14,
              color: colors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ==========================================
// FlightDashboard（深色模式適配）
// ==========================================
class FlightDashboard extends StatefulWidget {
  final String type;
  final List<dynamic> flights;

  const FlightDashboard({
    super.key,
    required this.flights,
    required this.type,
  });

  @override
  State<FlightDashboard> createState() => _FlightDashboardState();
}

class _FlightDashboardState extends State<FlightDashboard> {
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final totalPages = (widget.flights.length / 10).ceil();
    final pageFlights =
        widget.flights.skip(_currentPage * 10).take(10).toList();

    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              const SizedBox(height: 6),
              ...pageFlights.map((flight) => _buildFlightCard(flight)),
              if (pageFlights.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      AppLocalizations.of(context)!.text_780,
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        _buildPaginationControls(totalPages),
      ],
    );
  }

  Widget _buildPaginationControls(int totalPages) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            color: _currentPage > 0 ? colors.info : colors.textHint,
            onPressed:
                _currentPage > 0 ? () => setState(() => _currentPage--) : null,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: colors.mutedBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              context.l10n.commonPageIndicator(_currentPage + 1, totalPages),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: colors.info,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            color:
                _currentPage < totalPages - 1 ? colors.info : colors.textHint,
            onPressed: _currentPage < totalPages - 1
                ? () => setState(() => _currentPage++)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            widget.type == "Departure"
                ? Icons.flight_takeoff
                : Icons.flight_land,
            color: colors.info,
            size: 16,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              widget.type == "Departure"
                  ? AppLocalizations.of(context)!.text_749
                  : AppLocalizations.of(context)!.text_748,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: colors.info,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlightCard(Map<String, dynamic> flight) {
    final colors = context.appColors;
    final delayMinutes = _calculateDelayMinutes(flight);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFlightHeader(flight),
            Divider(height: 12, thickness: 0.8, color: colors.divider),
            _buildFlightDetails(flight, delayMinutes),
          ],
        ),
      ),
    );
  }

  Widget _buildFlightHeader(Map<String, dynamic> flight) {
    final colors = context.appColors;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: colors.mutedBackground,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            Icons.airplanemode_active,
            color: colors.info,
            size: 16,
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${flight['AirlineID'] ?? ''}${flight['FlightNumber'] ?? ''}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: colors.textPrimary,
              ),
            ),
            Text(
              flight['IsCargo'] == 'true'
                  ? AppLocalizations.of(context)!.text_781
                  : AppLocalizations.of(context)!.text_782,
              style: TextStyle(color: colors.textSecondary, fontSize: 11),
            ),
          ],
        ),
        const Spacer(),
        _buildStatusIndicator(
          widget.type == 'Departure'
              ? flight['DepartureRemark']
              : flight['ArrivalRemark'],
        ),
      ],
    );
  }

  Widget _buildFlightDetails(Map<String, dynamic> flight, int delayMinutes) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildTimeItem(
            AppLocalizations.of(context)!.text_783,
            widget.type == 'Departure'
                ? flight['ScheduleDepartureTime']
                : flight['ScheduleArrivalTime'],
          ),
          _buildTimeItem(
            AppLocalizations.of(context)!.text_784,
            widget.type == 'Departure'
                ? flight['ActualDepartureTime']
                : flight['ActualArrivalTime'],
            isDelayed: delayMinutes > 0,
          ),
          _buildDelayItem(delayMinutes),
          _buildInfoItem(
            AppLocalizations.of(context)!.text_785,
            flight['Terminal'] ?? '--',
          ),
          if (!(flight['IsCargo'] ?? false))
            _buildInfoItem(
              AppLocalizations.of(context)!.text_786,
              flight['BaggageClaim'] ?? '--',
            ),
          _buildInfoItem(
            AppLocalizations.of(context)!.text_787,
            flight['Gate'] ?? '--',
          ),
        ],
      ),
    );
  }

  Widget _buildTimeItem(String label, String? time, {bool isDelayed = false}) {
    final colors = context.appColors;
    return Column(
      children: [
        Text(label,
            style: TextStyle(fontSize: 10, color: colors.textSecondary)),
        const SizedBox(height: 3),
        Text(
          _formatTime(time),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDelayed ? colors.danger : colors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildDelayItem(int minutes) {
    final colors = context.appColors;
    final Color textColor = minutes > 0
        ? colors.danger
        : minutes < 0
            ? colors.success
            : colors.textSecondary;

    return Column(
      children: [
        Text(
          AppLocalizations.of(context)!.text_788,
          style: TextStyle(fontSize: 10, color: colors.textHint),
        ),
        const SizedBox(height: 3),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: textColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '${minutes > 0 ? '+' : ''}$minutes',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem(String label, String value) {
    final colors = context.appColors;
    return Column(
      children: [
        Text(label,
            style: TextStyle(fontSize: 10, color: colors.textSecondary)),
        const SizedBox(height: 3),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: colors.mutedBackground,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusIndicator(String? status) {
    final s = status ?? '';
    final indicatorStyle = _getStatusStyle(s);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: indicatorStyle['backgroundColor'] as Color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: indicatorStyle['borderColor'] as Color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            indicatorStyle['icon'] as IconData,
            size: 10,
            color: indicatorStyle['textColor'] as Color,
          ),
          const SizedBox(width: 2),
          Flexible(
            child: Text(
              s,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: indicatorStyle['textColor'] as Color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getStatusStyle(String status) {
    final colors = context.appColors;
    if (status.contains('DEPARTED') || status.contains('出發')) {
      return {
        'icon': Icons.flight_takeoff,
        'backgroundColor': colors.info.withValues(alpha: 0.1),
        'borderColor': colors.info.withValues(alpha: 0.3),
        'textColor': colors.info,
      };
    }
    if (status.contains('ARRIVED') || status.contains('到達')) {
      return {
        'icon': Icons.flight_land,
        'backgroundColor': colors.success.withValues(alpha: 0.1),
        'borderColor': colors.success.withValues(alpha: 0.3),
        'textColor': colors.success,
      };
    }
    if (status.contains('CANCELLED') || status.contains('取消')) {
      return {
        'icon': Icons.cancel,
        'backgroundColor': colors.danger.withValues(alpha: 0.1),
        'borderColor': colors.danger.withValues(alpha: 0.3),
        'textColor': colors.danger,
      };
    }
    if (status.contains('延誤') || status.contains('Delayed')) {
      return {
        'icon': Icons.access_time,
        'backgroundColor': colors.warning.withValues(alpha: 0.1),
        'borderColor': colors.warning.withValues(alpha: 0.3),
        'textColor': colors.warning,
      };
    }
    return {
      'icon': Icons.airplanemode_active,
      'backgroundColor': colors.mutedBackground,
      'borderColor': colors.border,
      'textColor': colors.textPrimary,
    };
  }

  int _calculateDelayMinutes(Map<String, dynamic> flight) {
    try {
      final scheduled = DateTime.parse(widget.type == 'Departure'
          ? flight['ScheduleDepartureTime']
          : flight['ScheduleArrivalTime']);
      final actual = DateTime.parse(widget.type == 'Departure'
          ? flight['ActualDepartureTime']
          : flight['ActualArrivalTime']);
      return actual.difference(scheduled).inMinutes;
    } catch (e) {
      return 0;
    }
  }

  String _formatTime(String? isoTime) {
    if (isoTime == null) return '--:--';
    // 航班時間一律以台灣時間顯示，不受裝置時區影響。
    final dt = TaiwanTime.parseApi(isoTime);
    return dt != null ? TransitFormat.time(dt) : '--:--';
  }
}

// ==========================================
// FlightInfoCard（深色模式適配）
// ==========================================
enum FlightStatus { onTime, delayed, canceled, landed }

class FlightInfoCard extends StatefulWidget {
  final Map<String, dynamic> flight;

  const FlightInfoCard({super.key, required this.flight});

  @override
  State<FlightInfoCard> createState() => _FlightInfoCardState();
}

class _FlightInfoCardState extends State<FlightInfoCard>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _rotationAnimation = Tween(begin: 0.0, end: 0.5).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatTime(String? isoTime) {
    if (isoTime == null) return '--:--';
    final date = TaiwanTime.parseApi(isoTime);
    return date != null ? TransitFormat.time(date) : '--:--';
  }

  Color _getStatusColor(BuildContext context) {
    final colors = context.appColors;
    final remark = (isDeparture
            ? widget.flight['DepartureRemark']
            : widget.flight['ArrivalRemark']) ??
        '';

    final l10n = AppLocalizations.of(context)!;
    if (remark.contains(l10n.text_788)) return colors.warning;
    if (remark.contains(l10n.text_789)) return colors.success;
    if (remark.contains(l10n.text_36)) return colors.danger;
    return colors.info;
  }

  bool get isArrival =>
      widget.flight['ArrivalRemark'] != null &&
      widget.flight['DepartureRemark'] == null;

  bool get isDeparture =>
      widget.flight['DepartureRemark'] != null &&
      widget.flight['ArrivalRemark'] == null;

  String get airportCode => isDeparture
      ? widget.flight['DepartureAirportID'] ?? '--'
      : widget.flight['ArrivalAirportID'] ?? '--';

  String get terminal => isDeparture
      ? widget.flight['DepartureTerminal'] ?? '--'
      : widget.flight['ArrivalTerminal'] ?? '--';

  String get gate => isDeparture
      ? widget.flight['DepartureGate'] ?? '--'
      : widget.flight['ArrivalGate'] ?? '--';

  Widget _buildAirlineBadge(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: colors.mutedBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          widget.flight['AirlineID'] ?? '--',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colors.info,
          ),
        ),
      ),
    );
  }

  Widget _buildTimeComparison(BuildContext context) {
    final colors = context.appColors;
    final scheduledTime = isDeparture
        ? widget.flight['ScheduleDepartureTime']
        : widget.flight['ScheduleArrivalTime'];
    final actualTime = isDeparture
        ? widget.flight['ActualDepartureTime']
        : widget.flight['ActualArrivalTime'];
    final estimatedTime = isDeparture
        ? widget.flight['EstimatedDepartureTime']
        : widget.flight['EstimatedArrivalTime'];
    final remark = isDeparture
        ? widget.flight['DepartureRemark']
        : widget.flight['ArrivalRemark'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.airportScheduledTime(_formatTime(scheduledTime)),
          style: TextStyle(color: colors.textSecondary),
        ),
        if (actualTime != null)
          Text(
            context.l10n.airportActualTime(_formatTime(actualTime)),
            style: TextStyle(
              color: _getStatusColor(context),
              fontWeight: FontWeight.w600,
            ),
          )
        else if (estimatedTime != null)
          Text(
            // 原本只顯示「預估時間：」卻漏了時間本身。
            context.l10n.airportEstimatedTimeValue(_formatTime(estimatedTime)),
            style: TextStyle(
              // warning 只用於圖示/色塊，文字用 warningText 才有 4.5:1。
              color: colors.warningText,
              fontWeight: FontWeight.w600,
            ),
          ),
        if (remark != null && remark.toString().trim().isNotEmpty)
          Text(
            context.l10n.airportRemark('$remark'),
            style: TextStyle(color: colors.danger),
          ),
      ],
    );
  }

  Widget _buildDetailRow(
      BuildContext context, IconData icon, String title, String value) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: colors.textSecondary),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(fontSize: 12, color: colors.textHint)),
              Text(
                value,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: colors.textPrimary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final statusColor = _getStatusColor(context);

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: colors.cardBackground,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          setState(() {
            _expanded = !_expanded;
            _expanded ? _controller.forward() : _controller.reverse();
          });
        },
        child: AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAirlineBadge(context),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  '${widget.flight['AirlineID']} ${widget.flight['FlightNumber']}',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  isDeparture ? l10n.text_67 : l10n.text_68,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            context.l10n.airportTerminal(airportCode, terminal),
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: colors.textSecondary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(child: _buildTimeComparison(context)),
                    Icon(
                      isDeparture ? Icons.flight_takeoff : Icons.flight_land,
                      size: 32,
                      color: colors.info,
                    ),
                  ],
                ),
                if (_expanded)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.4,
                      ),
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Divider(height: 24, color: colors.divider),
                            _buildDetailRow(
                              context,
                              Icons.departure_board,
                              l10n.text_787,
                              gate,
                            ),
                            if (isArrival)
                              _buildDetailRow(
                                context,
                                Icons.luggage,
                                l10n.text_790,
                                widget.flight['BaggageClaim'] ?? '--',
                              ),
                            _buildDetailRow(
                              context,
                              Icons.assignment_ind,
                              l10n.text_791,
                              widget.flight['CheckCounter'] ?? '--',
                            ),
                            _buildDetailRow(
                              context,
                              Icons.update,
                              l10n.text_792,
                              _formatTime(widget.flight['UpdateTime']),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _expanded
                      ? Icon(Icons.expand_less,
                          color: colors.textSecondary, key: const ValueKey(1))
                      : RotationTransition(
                          turns: _rotationAnimation,
                          child: Icon(Icons.expand_more,
                              color: colors.textSecondary,
                              key: const ValueKey(2)),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
