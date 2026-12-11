import 'dart:convert';
import 'dart:async';

import 'package:com.rsmn574.app/core/error/app_error_handler.dart';

import 'package:com.rsmn574.app/features/railway/data/pages/hsr_schedule_page.dart';
import 'package:com.rsmn574.app/features/bus/data/pages/bus_time_page.dart';
import 'package:com.rsmn574.app/features/railway/data/pages/train_schedule_page.dart';
import 'package:com.rsmn574.app/features/notification/data/services/arrival_reminder_task.dart';
import 'package:com.rsmn574.app/core/utils/convert.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:com.rsmn574.app/features/railway/data/state/railway_provider.dart';
import 'package:com.rsmn574.app/database/get_data.dart';
import 'package:com.rsmn574.app/database/sql/schedule.dart';
import 'package:com.rsmn574.app/models/bus_route.dart';
import 'package:com.rsmn574.app/const/app_colors.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/const/transit_brand_colors.dart';
import 'package:com.rsmn574.app/const/app_design_tokens.dart';
import 'package:com.rsmn574.app/design_system/components/app_navigation.dart';
import 'package:com.rsmn574.app/design_system/design_system.dart';

// 定義品牌色（保留品牌識別）
// 業者識別色統一由 TransitBrandColors 管理。
const Color hsrOrange = TransitBrandColors.thsr;
const Color traBlue = TransitBrandColors.tra;
const Color busBlue = Color(0xFF2196F3);

class Commute extends StatefulWidget {
  @override
  _CommuteState createState() => _CommuteState();
}

class _CommuteState extends State<Commute> with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();

  /// 頂部「通勤／旅行」分頁（設計系統 AppTabBar），與 PageView 雙向同步。
  late final TabController _tabController =
      TabController(length: 2, vsync: this);
  List<Map<String, dynamic>> scheduleData = [];

  @override
  void initState() {
    super.initState();
    fetchScheduleData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> scheduleTodayReminders() async {
    final data = scheduleData;
    final now = DateTime.now();
    bool isToday(DateTime t) =>
        t.year == now.year && t.month == now.month && t.day == now.day;

    final todayItems = data.where((item) {
      final t = item['time'];
      if (t == null) return false;
      final dt = t is String
          ? DateTime.parse(t)
          : t is DateTime
              ? t
              : null;
      return dt != null && isToday(dt);
    }).toList();

    for (final item in todayItems) {
      final type = item['type'] as String;
      // 上車提醒目前只支援公車：先前火車行程也呼叫 startReminder，丟出 ArgumentError
      // 後整個迴圈中斷，後面的公車行程也排不進去。
      if (type != 'bus') continue;
      final routeName = item['Route'].toString();
      final routeID = item['routeID']?.toString() ?? '';
      final city = item['city']?.toString() ?? '';
      final other = item['other'];
      final stopID =
          other?['StopID']?.toString() ?? item['StopID']?.toString() ?? '';
      final UserStartingStopName = item['UserStartingStopName'] ?? '';
      final UserDestinationStopName = item['UserDestinationStopName'] ?? '';
      if (stopID.isEmpty) {
        debugPrint("第 ${item['id']} 筆缺少 stopID，跳過");
        continue;
      }

      try {
        await startReminder(
          transportType: type,
          routeName: routeName,
          routeID: routeID,
          city: city,
          stopID: stopID,
          UserStartingStopName: UserStartingStopName,
          UserDestinationStopName: UserDestinationStopName,
        );
      } on Exception catch (e, st) {
        // 單筆失敗不影響其他行程。
        unawaited(AppErrorHandler.recordNonFatal(e, st,
            feature: 'commute', reason: 'reminder'));
      }
    }
  }

  Future<void> fetchScheduleData() async {
    final data = await context.read<RailwayProvider>().loadSchedules();

    setState(() {
      scheduleData = data;
    });

    scheduleTodayReminders();
  }

  Future<void> _onRefresh() async {
    await fetchScheduleData();
  }

  Widget _buildCommutePage(String category) {
    final colors = context.appColors;
    final filteredData = scheduleData.where((item) {
      return (item["category"] ?? '').toString().toLowerCase() ==
          category.toLowerCase();
    }).toList();

    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: colors.info,
      child: filteredData.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              itemCount: filteredData.length,
              itemBuilder: (context, index) {
                final item = filteredData[index];
                return _buildScheduleCard(item);
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    final colors = context.appColors;
    // 橫向或大字級時高度不足：改為可捲動，避免下方按鈕被推出畫面。
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_note, size: 80, color: colors.textHint),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.text_37,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)!.text_38,
              style: TextStyle(fontSize: 14, color: colors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _showAddTripSources,
              icon: const Icon(Icons.add),
              label: Text(AppLocalizations.of(context)!.text_39),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 「新增行程」：行程是在臺鐵／高鐵查詢結果的車次上按「加入行程」存入，
  /// 這裡讓使用者選擇要到哪個查詢頁（AUD-01：原本按鈕沒有任何作用）。
  Future<void> _showAddTripSources() {
    final l10n = context.l10n;
    return showAppBottomSheet<void>(
      context,
      builder: (sheetContext) => SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSectionHeader(title: l10n.commuteAddTripSheetTitle),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
              child: Text(
                l10n.commuteAddTripSheetHint,
                style: Theme.of(sheetContext)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: sheetContext.appColors.textSecondary),
              ),
            ),
            AppListTile(
              leadingIcon: Icons.train_rounded,
              title: l10n.commuteAddTripFromTra,
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.pushNamed(context, 'train');
              },
            ),
            AppListTile(
              leadingIcon: Icons.directions_railway_filled_rounded,
              title: l10n.commuteAddTripFromThsr,
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.pushNamed(context, 'HSR');
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 長按行程卡的選項：原本是自製動畫對話框（彈跳縮放、漸層底、寫死圓角 20、
  /// 字級 22），改為設計系統底部面板＋列表列。原本的「編輯行程」選項沒有任何作用
  /// （點擊不做事），已移除；座位號碼仍由卡片上的座位徽章編輯。
  Future<void> _dialogBuilder(BuildContext context, Map<String, dynamic> data) {
    final l10n = AppLocalizations.of(context)!;
    return showAppBottomSheet<void>(
      context,
      builder: (sheetContext) => SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSectionHeader(title: l10n.text_40),
            AppListTile(
              leadingIcon: Icons.info_outline_rounded,
              title: l10n.text_41,
              onTap: () {
                Navigator.pop(sheetContext);
                _showScheduleInfo(data);
              },
            ),
            AppListTile(
              leadingIcon: Icons.delete_outline_rounded,
              iconTone: AppIconTone.danger,
              title: l10n.text_43,
              showChevron: false,
              onTap: () {
                Navigator.pop(sheetContext);
                _removeSchedule(data);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _removeSchedule(Map<String, dynamic> data) async {
    final l10n = AppLocalizations.of(context)!;
    final schedule = ScheduleModel(
      type: data['type'],
      id: data['id'],
      route: data['Route'],
    );
    final result =
        await context.read<RailwayProvider>().removeSchedule(schedule);
    if (!mounted) return;
    if (result == 100) {
      fetchScheduleData();
      showAppSnackBar(context, message: l10n.text_46, tone: AppTone.success);
    } else {
      showAppSnackBar(
        context,
        message: result == -1 ? l10n.text_45 : l10n.text_47,
        tone: AppTone.danger,
      );
    }
    await removeReminder(data['Route'].toString());
  }

  void _showScheduleInfo(Map<String, dynamic> data) {
    final l10n = AppLocalizations.of(context)!;
    String field(String key) => '${data[key] ?? ''}';
    showAppDialog(
      context,
      icon: Icons.route_rounded,
      title: l10n.text_48,
      confirmLabel: l10n.text_44,
      showCancel: false,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppKeyValueRow(label: l10n.text_49, value: field('StartingStopName')),
          AppKeyValueRow(label: l10n.text_50, value: field('FinalStopName')),
          AppKeyValueRow(
              label: l10n.text_51, value: field('UserStartingStopName')),
          AppKeyValueRow(
              label: l10n.text_52, value: field('UserDestinationStopName')),
        ],
      ),
    );
  }

  Widget _buildBusCard(Map<String, dynamic> data) {
    final colors = context.appColors;
    const Color primaryBusColor = busBlue;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onLongPress: () => _dialogBuilder(context, data),
            onTap: () async {
              if (data['type'] == "bus") {
                final BusRoute route;
                try {
                  route = BusRoute.fromJson(await getBusRouteWithId(
                      city: cityNameConverter(data['city']),
                      routeId: data["routeID"].toString()));
                } catch (e) {
                  // 路線資料來自 MySQL：連線失敗時提示，不讓點擊變成未處理例外。
                  debugPrint('[Commute] getBusRouteWithId failed: $e');
                  if (!context.mounted) return;
                  showAppSnackBar(
                    context,
                    message: context.l10n.text_108,
                    tone: AppTone.danger,
                  );
                  return;
                }
                if (!context.mounted) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BusTime(
                        routeName: route.routeZh,
                        departureStopName: route.departureStopNameZh,
                        destinationStopName: route.destinationStopNameZh,
                        operators: route.operatorName,
                        routeMapImageUrl: route.routeMapUrl,
                        city: route.routeCity ?? 'InterCity',
                        routeID: route.routeId,
                        hasSubRoutes: route.hasSubRoute,
                        data: route),
                  ),
                );
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.directions_bus_rounded,
                              color: primaryBusColor, size: 28),
                          const SizedBox(width: 10),
                          Text(
                            data['Route'] ??
                                AppLocalizations.of(context)!.text_53,
                            style: TextStyle(
                              fontSize: 24,
                              color: colors.textPrimary,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: primaryBusColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          data['city'] ?? AppLocalizations.of(context)!.text_54,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: primaryBusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _buildStationPoint(
                          label: AppLocalizations.of(context)!.text_55,
                          name: data['UserStartingStopName'] ??
                              AppLocalizations.of(context)!.text_56,
                          align: CrossAxisAlignment.start),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            children: [
                              Icon(Icons.arrow_forward,
                                  color: colors.textHint, size: 20),
                              const SizedBox(height: 4),
                              Container(height: 1, color: colors.divider),
                            ],
                          ),
                        ),
                      ),
                      _buildStationPoint(
                          label: AppLocalizations.of(context)!.text_57,
                          name: data['UserDestinationStopName'] ??
                              AppLocalizations.of(context)!.text_56,
                          align: CrossAxisAlignment.end),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Divider(height: 1, color: colors.divider),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.text_58,
                        style: TextStyle(fontSize: 12, color: colors.textHint),
                      ),
                      Text(
                        'ID: ${data['routeID'] ?? '--'}',
                        style: TextStyle(
                            fontSize: 11,
                            color: colors.textHint,
                            fontFamily: 'RobotoMono'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStationPoint(
      {required String label,
      required String name,
      required CrossAxisAlignment align}) {
    final colors = context.appColors;
    return Expanded(
      flex: 2,
      child: Column(
        crossAxisAlignment: align,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: colors.textHint),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Future<void> _editSeatNumber(
      BuildContext context,
      TextEditingController controller,
      Map<String, dynamic> data,
      String type) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAppDialog(
      context,
      icon: Icons.event_seat_rounded,
      title: l10n.text_59,
      confirmLabel: l10n.text_35,
      cancelLabel: l10n.text_36,
      content: AppTextField(
        controller: controller,
        hint: l10n.text_60,
        textInputAction: TextInputAction.done,
      ),
    );
    if (confirmed != true || !mounted) return;
    var newSeatNumber = controller.text.trim();
    if (newSeatNumber.isEmpty) return;
    // 原輸入框限制 10 字（maxLength）；AppTextField 沒有字數限制，於送出時截斷。
    if (newSeatNumber.length > 10) {
      newSeatNumber = newSeatNumber.substring(0, 10);
    }
    final schedule = ScheduleModel(
        id: data["id"],
        type: type,
        route: data['Route'],
        startingStopName: data['UserStartingStopName'],
        finalStopName: data['UserDestinationStopName'],
        seatNumber: newSeatNumber);

    final output =
        await this.context.read<RailwayProvider>().updateSchedule(schedule);
    if (!mounted) return;
    final ok = output == 100;
    showAppSnackBar(
      this.context,
      message: ok ? l10n.text_62 : l10n.text_61,
      tone: ok ? AppTone.success : AppTone.danger,
    );
  }

  Widget _buildScheduleCard(Map<String, dynamic> data) {
    final colors = context.appColors;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onLongPress: () => _dialogBuilder(context, data),
            onTap: () async {
              var trainData = await context.read<RailwayProvider>().thsrTrain(
                    int.parse(data['Route'].replaceAll(RegExp(r'[^0-9]'), ''))
                        .toString()
                        .padLeft(4, '0'),
                    (DateTime.parse((data["time"]))),
                  );
              if (data['type'] == "train") {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TrainSchedulePage(
                        type: 'trainNo',
                        time: (DateTime.parse((data["time"]))),
                        trainNo: int.parse(
                            data['Route'].replaceAll(RegExp(r'[^0-9]'), ''))),
                  ),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HSRSchedulePage(
                      trainData: trainData,
                      type: 'trainNo',
                      time: (DateTime.parse((data["time"]))),
                    ),
                  ),
                );
              }
            },
            child: _buildInnerContent(data),
          ),
        ),
      ),
    );
  }

  Widget _buildInnerContent(Map<String, dynamic> data) {
    switch (data['type']) {
      case 'train':
        return _buildTrainCard(data);
      case 'HSR':
        return _buildHSRCard(data);
      default:
        return _buildBusCard(data);
    }
  }

  Widget _buildTrainStationInfo(String? name, String type) {
    bool isStart = type == "START";

    return Column(
      crossAxisAlignment:
          isStart ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text(
          isStart ? 'DEPARTURE' : 'ARRIVAL',
          style: TextStyle(
            color: Colors.orangeAccent.withValues(alpha: 0.8),
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          isStart
              ? AppLocalizations.of(context)!.text_63
              : AppLocalizations.of(context)!.text_64,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name ?? '--',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            shadows: [
              Shadow(
                color: Colors.black26,
                offset: Offset(0, 2),
                blurRadius: 4,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrainCard(Map<String, dynamic> data) {
    String seatNumber = data['seatNumber'] ?? '';
    TextEditingController seatController =
        TextEditingController(text: seatNumber);
    String trainType =
        convertTrainType(json.decode(data["other"])["trainType"]);

    return Container(
      // 台鐵識別色票卡（固定品牌色，深淺主題相同）
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [TransitBrandColors.tra, Color(0xFF005BA1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(trainType,
                    style: const TextStyle(
                        color: Colors.orangeAccent,
                        fontWeight: FontWeight.bold)),
                Text(data['Route'] ?? '',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildTrainStationInfo(data['UserStartingStopName'], "START"),
                const Expanded(child: DashLineConnector()),
                _buildTrainStationInfo(data['UserDestinationStopName'], "END"),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text(
                    DateFormat('MM/dd HH:mm')
                        .format(DateTime.parse(data["time"])),
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12)),
                const Spacer(),
                // trainType 是 convertTrainType() 的資料值（固定中文），
                // 不可與翻譯後文字比較，否則英文介面的區間車也會顯示座位。
                if (trainType != '區間車' && trainType != '區間快')
                  _buildSeatBadge(
                      seatNumber,
                      () => _editSeatNumber(
                          context, seatController, data, "train"),
                      isDark: true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHSRCard(Map<String, dynamic> data) {
    final colors = context.appColors;
    String seatNumber = data['seatNumber'] ?? '';
    TextEditingController seatController =
        TextEditingController(text: seatNumber);

    return Column(
      children: [
        // 頂部條（高鐵品牌橘，保持不變）
        Container(
          color: hsrOrange,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Icon(Icons.speed, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(context.l10n.railThsrBrand,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13)),
              const Spacer(),
              Text(data['Route'] ?? '',
                  style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'RobotoMono',
                      fontWeight: FontWeight.w900)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildRouteStation(AppLocalizations.of(context)!.text_67,
                      data['UserStartingStopName'], CrossAxisAlignment.start),
                  Icon(Icons.trending_flat, color: colors.textHint),
                  _buildRouteStation(AppLocalizations.of(context)!.text_68,
                      data['UserDestinationStopName'], CrossAxisAlignment.end),
                ],
              ),
              Divider(height: 32, color: colors.divider),
              Row(
                children: [
                  Icon(Icons.calendar_today,
                      size: 14, color: colors.textSecondary),
                  const SizedBox(width: 6),
                  Text(
                      DateFormat('yyyy/MM/dd')
                          .format(DateTime.parse(data["time"])),
                      style:
                          TextStyle(color: colors.textPrimary, fontSize: 13)),
                  const Spacer(),
                  _buildSeatBadge(
                      seatNumber,
                      () => _editSeatNumber(
                          context, seatController, data, "HSR")),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSeatBadge(String seat, VoidCallback onTap,
      {bool isDark = false}) {
    final colors = context.appColors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.2)
              : colors.mutedBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color:
                  isDark ? Colors.white30 : colors.info.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_seat,
                size: 14, color: isDark ? Colors.orangeAccent : colors.info),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                seat.isEmpty
                    ? AppLocalizations.of(context)!.text_69
                    : context.l10n.railSeat(seat),
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : colors.textPrimary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRouteStation(
      String label, String? name, CrossAxisAlignment align) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(label, style: TextStyle(color: colors.textHint, fontSize: 11)),
        Text(name ?? '--',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary)),
      ],
    );
  }

  Widget _buildHSRStation(String type, String stationName) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          type,
          style: TextStyle(
            color: colors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          stationName,
          style: TextStyle(
            color: colors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        )
      ],
    );
  }

  Widget _buildStationInfo(String type, String stationName) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          type,
          style: TextStyle(
              color: colors.textHint,
              fontSize: 12,
              fontWeight: FontWeight.w300),
        ),
        Text(
          stationName,
          style: TextStyle(
              color: colors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w500),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        )
      ],
    );
  }

  void _onTabTapped(int index) {
    final duration = AppMotion.of(context, AppMotion.normal);
    // 減少動態時直接跳頁（animateToPage 不接受 0 長度動畫）。
    if (duration == Duration.zero) {
      _pageController.jumpToPage(index);
    } else {
      _pageController.animateToPage(index,
          duration: duration, curve: AppMotion.standard);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildCommutePage("commute"),
      _buildCommutePage("trip"),
    ];

    return Column(
      children: [
        Material(
          color: context.appColors.cardBackground,
          child: AppTabBar(
            controller: _tabController,
            onTap: _onTabTapped,
            tabs: [
              AppTabItem(
                icon: Icons.directions_bus_rounded,
                label: context.l10n.text_70,
              ),
              AppTabItem(
                icon: Icons.airplanemode_active_rounded,
                label: context.l10n.text_71,
              ),
            ],
          ),
        ),
        Expanded(
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              // 目前頁由 TabController 記錄（AppTabBar 顯示選中狀態）。
              if (_tabController.index != index) {
                _tabController.animateTo(index);
              }
            },
            children: pages,
          ),
        ),
      ],
    );
  }
}

// 虛線連接器（用於台鐵深藍背景，保持白色）
class DashLineConnector extends StatelessWidget {
  const DashLineConnector({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      height: 1,
      child: LayoutBuilder(builder: (context, constraints) {
        return Flex(
          direction: Axis.horizontal,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
              (constraints.constrainWidth() / 5).floor(),
              (index) => const SizedBox(
                  width: 3,
                  height: 1,
                  child: DecoratedBox(
                      decoration: BoxDecoration(color: Colors.white38)))),
        );
      }),
    );
  }
}
