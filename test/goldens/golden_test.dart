@Tags(['golden'])
library;

import 'dart:io';

import 'package:com.rsmn574.app/features/settings/data/pages/legal_page.dart';
import 'package:com.rsmn574.app/features/startup/data/pages/onboarding_page.dart';
import 'package:com.rsmn574.app/core/widgets/app_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';

/// 主要畫面的視覺基準（繁中/英文 × 淺色/深色）。
///
/// 更新基準圖：flutter test --update-goldens test/goldens
///
/// 基準圖在 Windows 產生；Linux（CI）的字型渲染差異實測 0.75%～2.74%，
/// 超過比對容許值，所以只在 Windows 比對，其他平台標示略過。
final bool _skipGoldens = !Platform.isWindows;

void main() {
  Future<void> golden(
    WidgetTester tester,
    String name,
    Widget page, {
    required Locale locale,
    required ThemeMode mode,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester
        .pumpWidget(buildTestApp(page, locale: locale, themeMode: mode));
    await tester.pumpAndSettle();
    final lang = locale == en ? 'en' : 'zh';
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/${name}_${lang}_${mode.name}.png'),
    );
  }

  for (final locale in const [zhTW, en]) {
    for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('onboarding $locale $mode', (tester) async {
        await golden(
            tester, 'onboarding', OnboardingPage(onCompleted: () async {}),
            locale: locale, mode: mode);
      }, skip: _skipGoldens);

      testWidgets('legal $locale $mode', (tester) async {
        await golden(
            tester, 'legal', const LegalPage(section: LegalSection.privacy),
            locale: locale, mode: mode);
      }, skip: _skipGoldens);

      testWidgets('state views $locale $mode', (tester) async {
        await golden(
          tester,
          'state_views',
          Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  Expanded(
                    child: AppEmptyState(
                      message: context.l10n
                          .commonEmptyWithSubject(context.l10n.text_1),
                    ),
                  ),
                  Expanded(
                    child: AppLoadingError(
                      message: context.l10n.commonLoadFailed,
                      onRetry: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
          locale: locale,
          mode: mode,
        );
      }, skip: _skipGoldens);
    }
  }
}
