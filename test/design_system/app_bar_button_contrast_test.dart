import 'package:com.rsmn574.app/design_system/components/app_custom_bar.dart';
import 'package:com.rsmn574.app/design_system/foundations/transit_brand_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// Design System v2.1 已知問題：品牌底色頂部列（例如台鐵）的返回鍵底不可沿用淺色容器，
/// 否則淺色主題下白色圖示幾乎看不見。
void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('品牌底色頂部列的返回鍵圖示可辨識（$mode）', (tester) async {
      late Color fill;
      late Color fg;
      await tester.pumpWidget(buildTestApp(
        Builder(builder: (context) {
          final style =
              AppBarStyle.of(context, backgroundColor: TransitBrandColors.tra);
          fg = style.foreground;
          fill = Color.alphaBlend(
              appBarButtonFill(context, fg), TransitBrandColors.tra);
          return const SizedBox();
        }),
        themeMode: mode,
      ));
      expect(_contrast(fg, fill), greaterThanOrEqualTo(3.0),
          reason: '圖示與按鈕底對比（非文字 UI 元件 ≥ 3:1）');
    });
  }

  testWidgets('一般頂部列沿用 surfaceContainerHighest', (tester) async {
    await tester.pumpWidget(buildTestApp(Builder(builder: (context) {
      final cs = Theme.of(context).colorScheme;
      expect(appBarButtonFill(context, cs.primary), cs.surfaceContainerHighest);
      return const SizedBox();
    })));
  });
}
