import 'dart:convert';

import 'package:com.rsmn574.app/const/app_colors.dart';
import 'package:com.rsmn574.app/const/app_design_tokens.dart';
import 'package:com.rsmn574.app/const/map_styles.dart';
import 'package:com.rsmn574.app/const/regular_class.dart';
import 'package:com.rsmn574.app/const/regular_const.dart';
import 'package:com.rsmn574.app/const/transit_brand_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('Light / Dark / System', () {
    testWidgets('主題切換立即生效，重啟後保留', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final provider = await AppProvider.load();
      late BuildContext ctx;
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: Builder(
            builder: (context) => buildTestApp(
              Builder(builder: (c) {
                ctx = c;
                return const Scaffold();
              }),
              themeMode: context.watch<AppProvider>().themeMode,
            ),
          ),
        ),
      );

      await provider.setThemeMode(ThemeMode.dark);
      await tester.pumpAndSettle();
      expect(Theme.of(ctx).brightness, Brightness.dark);

      await provider.setThemeMode(ThemeMode.light);
      await tester.pumpAndSettle();
      expect(Theme.of(ctx).brightness, Brightness.light);

      await provider.setThemeMode(ThemeMode.dark);
      expect((await AppProvider.load()).themeMode, ThemeMode.dark);
    });

    testWidgets('System 模式跟隨裝置明暗', (tester) async {
      late BuildContext ctx;
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpWidget(buildTestApp(
        Builder(builder: (c) {
          ctx = c;
          return const Scaffold();
        }),
        themeMode: ThemeMode.system,
      ));
      expect(Theme.of(ctx).brightness, Brightness.dark);

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expect(Theme.of(ctx).brightness, Brightness.light);
    });
  });

  group('顏色基準與層級', () {
    test('淺色：Primary #1A73E8、Background #F8FAFD、Surface #EEF3FB', () {
      final t = AppThemes.lightTheme;
      expect(t.colorScheme.primary, const Color(0xFF1A73E8));
      expect(t.scaffoldBackgroundColor, const Color(0xFFF8FAFD));
      expect(t.colorScheme.surfaceContainer, const Color(0xFFEEF3FB));
    });

    test('深色：Primary #64B5F6、OLED 近黑背景、Surface 逐層提亮', () {
      final s = AppThemes.darkTheme.colorScheme;
      expect(s.primary, const Color(0xFF64B5F6));
      expect(s.surface.computeLuminance(), lessThan(0.01));
      final card = AppColors.dark.cardBackground;
      expect(
          card.computeLuminance(), greaterThan(s.surface.computeLuminance()));
      expect(s.surfaceContainer.computeLuminance(),
          greaterThanOrEqualTo(s.surface.computeLuminance()));
      expect(s.surfaceContainerHighest.computeLuminance(),
          greaterThan(s.surfaceContainer.computeLuminance()));
    });

    for (final theme in [AppThemes.lightTheme, AppThemes.darkTheme]) {
      final name = theme.brightness.name;
      final c = theme.extension<AppColors>()!;
      final s = theme.colorScheme;

      test('$name：主要文字與次要文字對比 ≥ 4.5', () {
        expect(contrast(c.textPrimary, s.surface), greaterThanOrEqualTo(4.5));
        expect(contrast(c.textSecondary, s.surface), greaterThanOrEqualTo(4.5));
        expect(contrast(c.textPrimary, c.cardBackground),
            greaterThanOrEqualTo(4.5));
        expect(contrast(c.warningText, c.cardBackground),
            greaterThanOrEqualTo(4.5));
        expect(contrast(c.primaryText, c.cardBackground),
            greaterThanOrEqualTo(4.5));
      });

      test('$name：Dialog / BottomSheet 使用主題色且文字可讀', () {
        expect(theme.dialogTheme.backgroundColor, s.surfaceContainer);
        expect(theme.bottomSheetTheme.backgroundColor, s.surfaceContainer);
        expect(contrast(s.onSurface, s.surfaceContainer),
            greaterThanOrEqualTo(4.5));
      });

      test('$name：語意色塊上的前景色（AppColors.onColor）對比 ≥ 4.5', () {
        for (final bg in [c.warning, c.success, c.danger, c.info, s.primary]) {
          expect(contrast(AppColors.onColor(bg), bg), greaterThanOrEqualTo(4.5),
              reason: bg.toString());
        }
      });

      test('$name：識別色當文字時自動提高到 4.5:1', () {
        for (final brand in [
          TransitBrandColors.thsr,
          TransitBrandColors.tra,
          TransitBrandColors.accentOrange,
          TransitBrandColors.accentTeal,
        ]) {
          final readable = TransitBrandColors.readableOn(brand, s.surface);
          expect(contrast(readable, s.surface), greaterThanOrEqualTo(4.5),
              reason: brand.toString());
        }
      });
    }
  });

  group('地圖', () {
    test('淺色/深色地圖樣式是合法 JSON，深色有底色設定', () {
      final light = jsonDecode(AppMapStyles.light) as List;
      final dark = jsonDecode(AppMapStyles.dark) as List;
      expect(light, isNotEmpty);
      expect(
          dark.any((e) =>
              e['elementType'] == 'geometry' && e['featureType'] == null),
          isTrue);
      // 深色樣式保留淺色的「隱藏商家 POI」規則，Marker 才清楚
      expect(dark.where((e) => e['featureType'] == 'poi.business'), isNotEmpty);
    });

    testWidgets('AppMapStyles.of 隨主題切換', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(buildTestApp(
        Builder(builder: (c) {
          ctx = c;
          return const SizedBox();
        }),
        themeMode: ThemeMode.dark,
      ));
      expect(AppMapStyles.of(ctx), AppMapStyles.dark);
    });
  });

  group('Design Tokens', () {
    test('間距、圓角、高度、動畫時間', () {
      expect(AppSpacing.pageMargin, 16);
      expect(AppRadius.xl, 20);
      expect(AppSizes.minTouchTarget, greaterThanOrEqualTo(48));
      expect(AppDurations.normal, AppMotion.normal);
      expect(AppElevation.overlay, greaterThan(AppElevation.card));
    });

    testWidgets('深色主題陰影高度為 0', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(buildTestApp(
        Builder(builder: (c) {
          ctx = c;
          return const SizedBox();
        }),
        themeMode: ThemeMode.dark,
      ));
      expect(AppElevation.of(ctx, AppElevation.card), 0);
    });
  });
}
