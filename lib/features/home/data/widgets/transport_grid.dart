import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:com.rsmn574.app/features/bus/data/pages/bus_page.dart';
import 'package:com.rsmn574.app/features/taxi/data/services/uber_ride_link_service.dart';

// 保持原有的 import
import '../../../../const/app_colors.dart';
import '../../../../const/surface_decoration.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:com.rsmn574.app/const/app_design_tokens.dart';
import 'package:com.rsmn574.app/design_system/components/app_navigation.dart';

class TransportGrid extends StatefulWidget {
  final Function(String) onClick;
  final bool isCollapsed; // 新增：控制是否為收合狀態

  const TransportGrid({
    super.key,
    required this.onClick,
    this.isCollapsed = false, // 預設為 false，保持向後相容
    this.taxiAvailable,
  });

  /// 是否顯示「計程車」入口。null＝依建置是否提供 `UBER_CLIENT_ID`：
  /// 未設定時叫車連結無法建立，整頁不能用，上架版不顯示入口（AUD-15）。
  final bool? taxiAvailable;

  @override
  State<TransportGrid> createState() => _TransportGridState();
}

class _TransportGridState extends State<TransportGrid> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // 每次 build 依目前語言產生（late final 會把第一次的語言快取住）。
  List<Map<String, String>> get transportOptions => [
        for (final option in _allTransportOptions)
          if (option['route'] != 'taxi' || _taxiAvailable) option,
      ];

  bool get _taxiAvailable =>
      widget.taxiAvailable ?? UberRideLinkService().isConfigured;

  List<Map<String, String>> get _allTransportOptions => [
        {
          'icon': 'assets/icons/airplane-outline.svg',
          'text': AppLocalizations.of(context)!.text_589,
          'route': 'plane'
        },
        {
          'icon': 'assets/icons/tram.svg',
          'text': AppLocalizations.of(context)!.text_585,
          'route': 'train'
        },
        {
          'icon': 'assets/icons/bus-outline.svg',
          'text': AppLocalizations.of(context)!.text_588,
          'route': 'bus'
        },
        {
          'icon': 'assets/icons/subway-outline.svg',
          'text': AppLocalizations.of(context)!.text_587,
          'route': 'metro'
        },
        {
          'icon': 'assets/icons/train-outline.svg',
          'text': AppLocalizations.of(context)!.text_586,
          'route': 'HSR'
        },
        {
          'icon': 'assets/icons/bicycle-outline.svg',
          'text': AppLocalizations.of(context)!.transportYoubike,
          'route': 'bike'
        },
        {
          'icon': 'assets/icons/car.svg',
          'text': AppLocalizations.of(context)!.text_691,
          'route': 'taxi'
        },
        {
          'icon': 'assets/icons/bus-outline.svg',
          'text': AppLocalizations.of(context)!.text_590,
          'route': 'IntercityBus'
        },
        {
          'icon': 'assets/icons/parking.svg',
          'text': AppLocalizations.of(context)!.text_497,
          'route': 'parking'
        },
        {
          'icon': 'assets/icons/ev-station.svg',
          'text': AppLocalizations.of(context)!.text_523,
          'route': 'EVStation'
        },
        {
          'icon': 'assets/icons/road.svg',
          'text': AppLocalizations.of(context)!.text_579,
          'route': 'traffic'
        },
        {
          'icon': 'assets/icons/ferry-outline.svg',
          'text': AppLocalizations.of(context)!.ferryTitle,
          'route': 'ferry'
        },
      ];

  @override
  Widget build(BuildContext context) {
    // 如果是收合狀態，顯示精簡的橫向列表
    if (widget.isCollapsed) {
      return _buildCollapsedLayout(context);
    }

    // 半展開 / 完全展開狀態：保留原本的網格與分頁邏輯
    return _buildExpandedLayout(context);
  }

  // ==========================================
  // 狀態 A：收合 (Collapsed) - 精簡橫向列表
  // ==========================================
  Widget _buildCollapsedLayout(BuildContext context) {
    // 收合時只取前 5 個最常用的交通工具
    final quickOptions = transportOptions.take(5).toList();

    // 高度隨系統字體縮放調整，避免放大字體時文字被裁切。
    final textScale = _textScale(context);
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 16),
      height: 85 * textScale, // 控制收合時的高度
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: quickOptions.length,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final option = quickOptions[index];
          return _buildQuickCard(
            context,
            option['icon']!,
            option['text']!,
            option['route']!,
          );
        },
      ),
    );
  }

  // ==========================================
  // 狀態 B & C：半展開/全展開 - 原始網格分頁
  // ==========================================
  Widget _buildExpandedLayout(BuildContext context) {
    const int itemsPerPage = 8;
    final totalPages = (transportOptions.length / itemsPerPage).ceil();
    final screenWidth = MediaQuery.sizeOf(context).width;
    final iconSize = screenWidth > 600 ? 30.0 : 26.0;
    // 每格高度 = 圖示容器 + 間距 + 兩行文字（依字體縮放）+ 緩衝。
    // 原本用固定 childAspectRatio + 固定 220 高度，字體放大後格子會溢出。
    final textScale = _textScale(context);
    final cellHeight = (iconSize + 16) + 4 + (13 * 1.3 * 2 * textScale) + 8;
    const rowSpacing = 4.0;
    final pageHeight = cellHeight * 2 + rowSpacing;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),
      decoration: SurfaceDecoration.cardShadow(context, radius: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: pageHeight,
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (int page) {
                  setState(() => _currentPage = page);
                },
                itemCount: totalPages,
                itemBuilder: (context, pageIndex) {
                  final start = pageIndex * itemsPerPage;
                  final end = (start + itemsPerPage) > transportOptions.length
                      ? transportOptions.length
                      : start + itemsPerPage;

                  final subList = transportOptions.sublist(start, end);

                  return GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: subList.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: screenWidth > 600 ? 24 : 8,
                      mainAxisSpacing: rowSpacing,
                      mainAxisExtent: cellHeight,
                    ),
                    itemBuilder: (context, index) {
                      final option = subList[index];

                      return _buildTransportCard(
                        context,
                        option['icon']!,
                        option['text']!,
                        option['route']!,
                        iconSize,
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            _buildPageIndicator(totalPages),
          ],
        ),
      ),
    );
  }

  // 原本的網格卡片
  Widget _buildTransportCard(BuildContext context, String icon, String text,
      String route, double iconSize) {
    final colors = context.appColors;

    return Semantics(
      button: true,
      label: text,
      excludeSemantics: true,
      child: InkWell(
        onTap: () => _onTransportTap(context, route, text),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        splashColor: colors.info.withOpacity(0.1),
        highlightColor: Colors.transparent,
        // 圖示靠上對齊：英文標籤換成兩行時，同一列圖示仍保持水平對齊
        // （實機英文介面原本「High-speed rail」那格圖示被往上推）。
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.infoContainer,
                shape: BoxShape.circle,
              ),
              child: SvgPicture.asset(
                icon,
                width: iconSize,
                height: iconSize,
                colorFilter: ColorFilter.mode(colors.info, BlendMode.srcIn),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Flexible(
              fit: FlexFit.loose,
              child: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 新增：收合狀態的精簡卡片
  Widget _buildQuickCard(
      BuildContext context, String icon, String text, String route) {
    final colors = context.appColors;

    return Semantics(
      button: true,
      label: text,
      excludeSemantics: true,
      child: InkWell(
        onTap: () => _onTransportTap(context, route, text),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          width: 72,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: colors.infoContainer.withOpacity(0.5), // 稍微淡化背景
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                icon,
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(colors.info, BlendMode.srcIn),
              ),
              const SizedBox(height: 6),
              Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageIndicator(int totalPages) {
    // 設計系統 AppPageIndicator：目前頁加長膠囊＋朗讀「第 N 頁，共 M 頁」，
    // 點圓點可直接換頁；減少動態時不播動畫。
    return AppPageIndicator(
      count: totalPages,
      index: _currentPage,
      onSelected: (page) {
        final duration = AppMotion.of(context, AppMotion.normal);
        // 減少動態時直接跳頁（animateToPage 不接受 0 長度動畫）。
        if (duration == Duration.zero) {
          _pageController.jumpToPage(page);
        } else {
          _pageController.animateToPage(page,
              duration: duration, curve: AppMotion.standard);
        }
      },
    );
  }

  /// 系統字體縮放倍率（限制上限，避免版面被撐到不可用）。
  double _textScale(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);

  void _onTransportTap(BuildContext context, String route, String text) {
    debugPrint("$text 頁面跳轉");
    if (route == "bus") {
      Navigator.push(
          context, MaterialPageRoute(builder: (context) => const Bus()));
    } else if (route == "bike") {
      widget.onClick("bike");
    } else {
      Navigator.pushNamed(context, route);
    }
  }
}
