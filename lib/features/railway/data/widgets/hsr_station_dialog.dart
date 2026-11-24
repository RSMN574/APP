import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:com.rsmn574.app/features/railway/data/state/railway_provider.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/const/app_colors.dart';
import 'package:com.rsmn574.app/const/transit_brand_colors.dart';

class StationDialog {
  // 高鐵主題色 - 保留高鐵橘
  static const Color primaryHSR = Color(0xFFDC5321); // 高鐵標準橘
  static const Color backgroundLight = Color(0xFFF8FAFD); // 通知中心背景色
  static const Color surfaceColor = Color(0xFFEEF3FB); // 通知中心表面色
  static const Color textPrimary = Color(0xFF2D3748); // 主要文字
  static const Color textSecondary = Color(0xFF718096); // 次要文字
  static const Color successGreen = Color(0xFF34C759); // 成功綠色
  static const Color errorRed = Color(0xFFFF3B30); // 錯誤紅色

  static Future<Map<String, dynamic>?> showStationDialog(
      BuildContext context) async {
    // 獲取高鐵車站數據
    final List<Map<String, dynamic>> stationDataMap =
        await context.read<RailwayProvider>().thsrStations();
    if (!context.mounted) return null;

    String? _selectedStation;
    Map<String, dynamic>? selectedStationData;

    return showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      barrierColor: context.appColors.scrim,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              elevation: 0,
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.all(20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.9,
                  height: MediaQuery.of(context).size.height * 0.7,
                  decoration: BoxDecoration(
                    color: context.appColors.cardBackground,
                    boxShadow: [
                      BoxShadow(
                        color: context.appColors.shadow,
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 頂部標題欄 - 高鐵橘漸層
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              TransitBrandColors.thsr,
                              TransitBrandColors.thsr.withOpacity(0.8)
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(24),
                            topRight: Radius.circular(24),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color:
                                    TransitBrandColors.onBrand.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.train_rounded,
                                color: TransitBrandColors.onBrand,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!.text_920,
                                    style: TextStyle(
                                      color: TransitBrandColors.onBrand,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppLocalizations.of(context)!.text_921,
                                    style: TextStyle(
                                      color: TransitBrandColors.onBrand
                                          .withOpacity(0.8),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // 關閉按鈕
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => Navigator.pop(context),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  child: Icon(
                                    Icons.close_rounded,
                                    color: TransitBrandColors.onBrand
                                        .withOpacity(0.8),
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 車站列表
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 標題列
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: TransitBrandColors.thsr
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.location_on_rounded,
                                      size: 16,
                                      color: TransitBrandColors.thsr,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    AppLocalizations.of(context)!.text_922,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: context.appColors.textPrimary,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: TransitBrandColors.thsr
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      context.l10n
                                          .unitStations(stationDataMap.length),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: TransitBrandColors.thsr,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // 車站列表
                              Expanded(
                                child: ListView.builder(
                                  itemCount: stationDataMap.length,
                                  itemBuilder: (context, index) {
                                    final station = stationDataMap[index];
                                    final stationName =
                                        station['StationName']['Zh_tw'];
                                    final stationEn =
                                        station['StationName']['En'];
                                    final stationID = station['StationID'];
                                    final isSelected =
                                        _selectedStation == stationName;

                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        color: isSelected
                                            ? TransitBrandColors.thsr
                                                .withOpacity(0.05)
                                            : Colors.transparent,
                                        border: isSelected
                                            ? Border.all(
                                                color: TransitBrandColors.thsr
                                                    .withOpacity(0.3),
                                                width: 1.5,
                                              )
                                            : null,
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: () => setState(() {
                                            _selectedStation = stationName;
                                            selectedStationData = station;
                                          }),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          splashColor: TransitBrandColors.thsr
                                              .withOpacity(0.1),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 14,
                                              horizontal: 16,
                                            ),
                                            child: Row(
                                              children: [
                                                // 車站圖標
                                                Container(
                                                  padding:
                                                      const EdgeInsets.all(8),
                                                  decoration: BoxDecoration(
                                                    color: isSelected
                                                        ? TransitBrandColors
                                                            .thsr
                                                        : TransitBrandColors
                                                            .thsr
                                                            .withOpacity(0.1),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                  ),
                                                  child: Icon(
                                                    Icons.train_rounded,
                                                    size: 18,
                                                    color: isSelected
                                                        ? TransitBrandColors
                                                            .onBrand
                                                        : TransitBrandColors
                                                            .thsr,
                                                  ),
                                                ),
                                                const SizedBox(width: 12),

                                                // 車站資訊
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        stationName,
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight: isSelected
                                                              ? FontWeight.w700
                                                              : FontWeight.w600,
                                                          color: isSelected
                                                              ? TransitBrandColors
                                                                  .thsr
                                                              : context
                                                                  .appColors
                                                                  .textPrimary,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        stationEn,
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color: context
                                                              .appColors
                                                              .textSecondary,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),

                                                // 車站代碼
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: context.appColors
                                                        .mutedBackground,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            20),
                                                  ),
                                                  child: Text(
                                                    stationID,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: context.appColors
                                                          .textSecondary,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),

                                                const SizedBox(width: 8),

                                                // 選中標記
                                                if (isSelected)
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(4),
                                                    decoration: BoxDecoration(
                                                      color: TransitBrandColors
                                                          .thsr,
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: Icon(
                                                      Icons.check_rounded,
                                                      size: 14,
                                                      color: TransitBrandColors
                                                          .onBrand,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // 底部按鈕區
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: context.appColors.cardBackground,
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(24),
                            bottomRight: Radius.circular(24),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: context.appColors.shadow,
                              blurRadius: 8,
                              offset: const Offset(0, -4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // 取消按鈕
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: context.appColors.border,
                                    width: 1,
                                  ),
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () => Navigator.pop(context),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 14),
                                      child: Center(
                                        child: Text(
                                          AppLocalizations.of(context)!.text_36,
                                          style: TextStyle(
                                            color:
                                                context.appColors.textSecondary,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),

                            // 確認按鈕
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  gradient: selectedStationData != null
                                      ? LinearGradient(
                                          colors: [
                                            TransitBrandColors.thsr,
                                            TransitBrandColors.thsr
                                                .withOpacity(0.8)
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        )
                                      : LinearGradient(
                                          colors: [
                                            context.appColors.textHint,
                                            context.appColors.textSecondary
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                  boxShadow: selectedStationData != null
                                      ? [
                                          BoxShadow(
                                            color: TransitBrandColors.thsr
                                                .withOpacity(0.3),
                                            blurRadius: 12,
                                            offset: const Offset(0, 6),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: selectedStationData != null
                                        ? () => Navigator.pop(
                                            context, selectedStationData)
                                        : null,
                                    borderRadius: BorderRadius.circular(12),
                                    splashColor: TransitBrandColors.onBrand
                                        .withOpacity(0.2),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 14),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.check_circle_rounded,
                                            color: TransitBrandColors.onBrand,
                                            size: 18,
                                          ),
                                          const SizedBox(width: 8),
                                          Flexible(
                                              child: Text(
                                            AppLocalizations.of(context)!
                                                .text_619,
                                            style: TextStyle(
                                              color: TransitBrandColors.onBrand,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          )),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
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
          },
        );
      },
    );
  }
}
