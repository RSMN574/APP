import 'dart:convert';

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

// 定義品牌色（保留品牌識別）
// 業者識別色統一由 TransitBrandColors 管理。
const Color hsrOrange = TransitBrandColors.thsr;
const Color traBlue = TransitBrandColors.tra;
const Color busBlue = Color(0xFF2196F3);

class Commute extends StatefulWidget {
  @override
  _CommuteState createState() => _CommuteState();
}

class _CommuteState extends State<Commute> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  List<Map<String, dynamic>> scheduleData = [];

  @override
  void initState() {
    super.initState();
    fetchScheduleData();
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
      if (type == 'train') {
        final routeName = item['Route'].toString();
        final routeID = item['routeID']?.toString() ?? '';
        final city = item['city']?.toString() ?? '';
        final UserStartingStopName = item['UserStartingStopName'] ?? '';
        final UserDestinationStopName = item['UserDestinationStopName'] ?? '';
        final other = item['other'];

        await startReminder(
          transportType: type,
          routeName: routeName,
          routeID: routeID,
          city: city,
          UserStartingStopName: UserStartingStopName,
          UserDestinationStopName: UserDestinationStopName,
        );
      } else if (type == 'bus') {
        final routeName = item['Route'].toString();
        final routeID = item['routeID']?.toString() ?? '';
        final city = item['city']?.toString() ?? '';
        final other = item['other'];
        final stopID =
            other?['StopID']?.toString() ?? item['StopID']?.toString() ?? '';
        final UserStartingStopName = item['UserStartingStopName'] ?? '';
        final UserDestinationStopName = item['UserDestinationStopName'] ?? '';
        if (stopID.isEmpty) {
          print("第 ${item['id']} 筆缺少 stopID，跳過");
          continue;
        }

        await startReminder(
          transportType: type,
          routeName: routeName,
          routeID: routeID,
          city: city,
          stopID: stopID,
          UserStartingStopName: UserStartingStopName,
          UserDestinationStopName: UserDestinationStopName,
        );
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
              onPressed: () {
                // TODO: 這裡加入導向新增行程的邏輯
              },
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

  Future<void> _dialogBuilder(BuildContext context, Map<String, dynamic> data) {
    final colors = context.appColors;
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AnimatedOpacity(
          opacity: 1.0,
          duration: const Duration(milliseconds: 300),
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 8,
            backgroundColor: colors.cardBackground,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutQuint,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colors.cardBackground, colors.mutedBackground],
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0.8, end: 1.0),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.elasticOut,
                    builder: (context, double value, child) {
                      return Transform.scale(
                        scale: value,
                        child: child,
                      );
                    },
                    child: Text(
                      AppLocalizations.of(context)!.text_40,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: colors.info,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutQuad,
                    decoration: BoxDecoration(
                      color: colors.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: colors.shadow,
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildDialogOption(
                            context,
                            Icons.info_outline_rounded,
                            AppLocalizations.of(context)!.text_41,
                            "info",
                            data),
                        Divider(
                          height: 1,
                          thickness: 0.5,
                          indent: 16,
                          endIndent: 16,
                          color: colors.divider,
                        ),
                        _buildDialogOption(context, Icons.edit_outlined,
                            AppLocalizations.of(context)!.text_42, "edit"),
                        Divider(
                          height: 1,
                          thickness: 0.5,
                          indent: 16,
                          endIndent: 16,
                          color: colors.divider,
                        ),
                        _buildDialogOption(
                            context,
                            Icons.delete_outline_rounded,
                            AppLocalizations.of(context)!.text_43,
                            "remove",
                            data),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                    builder: (context, double value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, 20 * (1 - value)),
                          child: child,
                        ),
                      );
                    },
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.info,
                          foregroundColor: AppColors.onColor(colors.info),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.text_44,
                          style: TextStyle(
                            color: AppColors.onColor(colors.info),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDialogOption(
      BuildContext context, IconData icon, String title, String id,
      [Map<String, dynamic>? other]) {
    final colors = context.appColors;
    return InkWell(
      onTap: () async {
        if (id == "remove") {
          final schedule = ScheduleModel(
            type: other?['type'],
            id: other?['id'],
            route: other?['Route'],
          );

          final result =
              await context.read<RailwayProvider>().removeSchedule(schedule);

          if (result == -1) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(AppLocalizations.of(context)!.text_45)));
          } else if (result == 100) {
            fetchScheduleData();
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(AppLocalizations.of(context)!.text_46)));
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(AppLocalizations.of(context)!.text_47)));
          }

          await removeReminder(other!['Route'].toString());
          Navigator.pop(context);
        } else if (id == "info") {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              final dialogColors = context.appColors;
              return AnimatedOpacity(
                opacity: 1.0,
                duration: const Duration(milliseconds: 300),
                child: Dialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 8,
                  backgroundColor: dialogColors.cardBackground,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutQuint,
                    padding: const EdgeInsets.symmetric(
                        vertical: 24, horizontal: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          dialogColors.cardBackground,
                          dialogColors.mutedBackground,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: dialogColors.shadow,
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TweenAnimationBuilder(
                          tween: Tween<double>(begin: 0.8, end: 1.0),
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.elasticOut,
                          builder: (context, double value, child) {
                            return Transform.scale(
                              scale: value,
                              child: child,
                            );
                          },
                          child: Text(
                            AppLocalizations.of(context)!.text_48,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: dialogColors.info,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        TweenAnimationBuilder(
                          tween: Tween<double>(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutQuad,
                          builder: (context, double value, child) {
                            return Opacity(
                              opacity: value,
                              child: Transform.translate(
                                offset: Offset(0, 20 * (1 - value)),
                                child: child,
                              ),
                            );
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildInfoRow(
                                  AppLocalizations.of(context)!.text_49,
                                  other?['StartingStopName'] ?? ''),
                              const SizedBox(height: 12),
                              _buildInfoRow(
                                  AppLocalizations.of(context)!.text_50,
                                  other?['FinalStopName'] ?? ''),
                              const SizedBox(height: 12),
                              _buildInfoRow(
                                  AppLocalizations.of(context)!.text_51,
                                  other?['UserStartingStopName'] ?? ''),
                              const SizedBox(height: 12),
                              _buildInfoRow(
                                  AppLocalizations.of(context)!.text_52,
                                  other?['UserDestinationStopName'] ?? ''),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        TweenAnimationBuilder(
                          tween: Tween<double>(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                          builder: (context, double value, child) {
                            return Opacity(
                              opacity: value,
                              child: Transform.translate(
                                offset: Offset(0, 20 * (1 - value)),
                                child: child,
                              ),
                            );
                          },
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: dialogColors.info,
                                foregroundColor:
                                    AppColors.onColor(dialogColors.info),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                              child: Text(
                                AppLocalizations.of(context)!.text_44,
                                style: TextStyle(
                                  color: AppColors.onColor(dialogColors.info),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: colors.info),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                title,
                style: TextStyle(fontSize: 18, color: colors.textPrimary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    final colors = context.appColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: colors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            color: colors.textPrimary,
          ),
        ),
      ],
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
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(context.l10n.text_108)));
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

  void _editSeatNumber(BuildContext context, TextEditingController controller,
      Map<String, dynamic> data, String type) {
    final colors = context.appColors;
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 8,
          backgroundColor: colors.cardBackground,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.cardBackground, colors.mutedBackground],
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.shadow,
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppLocalizations.of(context)!.text_59,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: colors.info,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: controller,
                  maxLength: 10,
                  style: TextStyle(color: colors.textPrimary),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.text_60,
                    hintStyle: TextStyle(color: colors.textHint),
                    counterText: "",
                    filled: true,
                    fillColor: colors.mutedBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.mutedBackground,
                          foregroundColor: colors.textPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.text_36,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          String newSeatNumber = controller.text.trim();
                          if (newSeatNumber.isNotEmpty) {
                            final schedule = ScheduleModel(
                                id: data["id"],
                                type: type,
                                route: data['Route'],
                                startingStopName: data['UserStartingStopName'],
                                finalStopName: data['UserDestinationStopName'],
                                seatNumber: newSeatNumber);

                            final output = await context
                                .read<RailwayProvider>()
                                .updateSchedule(schedule);

                            if (output == -1) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(
                                          AppLocalizations.of(context)!
                                              .text_61)));
                            } else if (output == 100) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(
                                          AppLocalizations.of(context)!
                                              .text_62)));
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(
                                          AppLocalizations.of(context)!
                                              .text_61)));
                            }
                          }
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.info,
                          foregroundColor: AppColors.onColor(colors.info),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.text_35,
                          style: TextStyle(
                            color: AppColors.onColor(colors.info),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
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
    final colors = context.appColors;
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
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildCommutePage("commute"),
      _buildCommutePage("trip"),
    ];

    return Column(
      children: [
        CustomBottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
        ),
        Expanded(
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            children: pages,
          ),
        ),
      ],
    );
  }
}

class CustomBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CustomBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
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
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildTabItem(
              context,
              index: 0,
              icon: Icons.directions_bus,
              label: AppLocalizations.of(context)!.text_70,
            ),
            _buildTabItem(
              context,
              index: 1,
              icon: Icons.airplanemode_active,
              label: AppLocalizations.of(context)!.text_71,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem(BuildContext context,
      {required int index, required IconData icon, required String label}) {
    final colors = context.appColors;
    final isSelected = index == currentIndex;
    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? colors.info : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: colors.info.withValues(alpha: 0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? AppColors.onColor(colors.info)
                  : colors.textSecondary,
            ),
            if (isSelected)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(
                  label,
                  style: TextStyle(
                    color: AppColors.onColor(colors.info),
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
          ],
        ),
      ),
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
