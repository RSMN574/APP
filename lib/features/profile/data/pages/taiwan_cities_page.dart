import 'package:com.rsmn574.app/core/widgets/app_custom_bar.dart';
import 'package:flutter/material.dart';

import 'package:com.rsmn574.app/core/city/taiwan_city.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';

class City {
  final String name;
  final String englishName;
  final String image; // 城市縮圖
  bool isCheckedIn;

  City({
    required this.name,
    required this.englishName,
    required this.image,
    this.isCheckedIn = false,
  });
}

class TaiwanCitiesPage extends StatefulWidget {
  const TaiwanCitiesPage({super.key});

  @override
  State<TaiwanCitiesPage> createState() => _TaiwanCitiesPageState();
}

class _TaiwanCitiesPageState extends State<TaiwanCitiesPage> {
  // 已有縮圖的縣市；名稱與順序來自 TaiwanCity（與全 App 城市選單一致）。
  static const _cityImages = {
    'Keelung': 'assets/cities/keelung.jpg',
    'Taipei': 'assets/cities/taipei.jpg',
    'NewTaipei': 'assets/cities/new_taipei.jpg',
    'Taichung': 'assets/cities/taichung.jpg',
    'Tainan': 'assets/cities/tainan.jpg',
    'Kaohsiung': 'assets/cities/kaohsiung.jpg',
  };

  late final List<City> _cities = [
    for (final c in TaiwanCity.enabled)
      if (_cityImages[c.tdxCityName] case final image?)
        City(
          name: c.displayName(Localizations.localeOf(context).languageCode),
          englishName: c.cityNameEn,
          image: image,
        ),
  ];

  void _toggleCheckIn(int index) {
    setState(() {
      _cities[index].isCheckedIn = !_cities[index].isCheckedIn;
    });

    // 打卡回饋
    if (_cities[index].isCheckedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(context.l10n.profileCheckInSuccess(_cities[index].name)),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppCustomBar(
        title: AppLocalizations.of(context)!.text_368,
        // 「切換地圖模式」按鈕已移除：空回呼、沒有地圖模式（2026-11-24 稽核）。
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        // 依寬度決定欄數：手機 2 欄、橫向與平板自動增加，卡片不會被拉得過大。
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          mainAxisSpacing: 16, // 上下間距
          crossAxisSpacing: 16, // 左右間距
          childAspectRatio: 0.85, // 卡片長寬比
        ),
        itemCount: _cities.length,
        itemBuilder: (context, index) {
          return _buildCityCard(_cities[index], index);
        },
      ),
    );
  }

  Widget _buildCityCard(City city, int index) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          if (colorScheme.brightness == Brightness.light)
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // 城市名稱與背景
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    color: colorScheme.primaryContainer.withValues(alpha: 0.5),
                    child: Center(
                      child: Icon(
                        Icons.location_city_rounded,
                        size: 40,
                        color: colorScheme.primary.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  // 大字級時整塊等比縮小，避免固定比例卡片底部溢出。
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        city.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        city.englishName,
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  ),
                ),
              ],
            ),

            // 打卡按鈕 (右上角)
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () => _toggleCheckIn(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: city.isCheckedIn
                        ? Theme.of(context).colorScheme.primary
                        : colorScheme.scrim.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                    // backdropFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                  ),
                  child: Icon(
                    city.isCheckedIn
                        ? Icons.beenhere_rounded
                        : Icons.add_location_alt_rounded,
                    size: 20,
                    color: colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
