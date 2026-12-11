import 'package:com.rsmn574.app/design_system/components/app_segmented_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  // 公車頁收藏分類列（第三十二批起改用設計系統 AppSegmentedControl，
  // 取代 BusFavoritesTabStrip）。與公車頁相同結構：Column 內放切換列 + Expanded 內容。
  // 回歸：stretch 未限制高度時會丟出版面例外、整個收藏區空白（實機發現）。
  Widget page(Locale locale, List<String> labels) => Scaffold(
        body: Column(
          children: [
            AppSegmentedControl<int>(
              segments: [
                for (final (i, icon) in const [
                  Icons.favorite,
                  Icons.favorite,
                  Icons.airport_shuttle,
                ].indexed)
                  AppSegment(value: i, label: labels[i], icon: icon),
              ],
              selected: 0,
              onChanged: (_) {},
            ),
            const Expanded(child: Placeholder()),
          ],
        ),
      );

  for (final width in const [320.0, 360.0, 411.0]) {
    testWidgets('三張卡在 ${width.toInt()}dp 完整顯示、無版面例外', (tester) async {
      tester.view.physicalSize = Size(width, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final (locale, labels) in [
        (zhTW, ['收藏路線', '收藏站牌', '接駁車']),
        (en, ['Saved routes', 'Saved stops', 'Shuttle bus']),
      ]) {
        await tester.pumpWidget(MediaQuery(
          data: MediaQueryData(
            size: Size(width, 780),
            textScaler: const TextScaler.linear(1.3),
          ),
          child: buildTestApp(page(locale, labels), locale: locale),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$locale');
        for (final l in labels) {
          final rect = tester.getRect(find.text(l));
          expect(rect.right, lessThanOrEqualTo(width), reason: l);
        }
      }
    });
  }
}
