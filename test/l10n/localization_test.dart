import 'dart:convert';
import 'dart:io';

import 'package:com.rsmn574.app/const/regular_class.dart';
import 'package:com.rsmn574.app/core/localization/app_language.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/core/localization/transit_formatters.dart';
import 'package:com.rsmn574.app/features/settings/data/pages/legal_page.dart';
import 'package:com.rsmn574.app/features/startup/data/pages/onboarding_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

Map<String, dynamic> _arb(String name) =>
    jsonDecode(File('lib/l10n/$name').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _placeholders(String text) {
  // 只取第一層 {name}（plural 內的 {count} 不重複計算）
  final names = <String>{};
  var depth = 0;
  for (var i = 0; i < text.length; i++) {
    if (text[i] == '{') {
      if (depth == 0) {
        final m = RegExp(r'\{(\w+)').matchAsPrefix(text, i);
        if (m != null) names.add(m.group(1)!);
      }
      depth++;
    } else if (text[i] == '}') {
      depth--;
    }
  }
  return names;
}

void main() {
  group('ARB 資源', () {
    final zh = _arb('app_zh.arb');
    final en = _arb('app_en.arb');
    Iterable<String> keys(Map<String, dynamic> m) =>
        m.keys.where((k) => !k.startsWith('@'));

    test('中英文 key 完全一致（缺少翻譯會在這裡失敗）', () {
      expect(keys(en).toSet().difference(keys(zh).toSet()), isEmpty);
      expect(keys(zh).toSet().difference(keys(en).toSet()), isEmpty);
    });

    test('沒有空白翻譯', () {
      for (final k in keys(zh)) {
        expect((zh[k] as String).trim(), isNotEmpty, reason: 'zh $k');
        expect((en[k] as String).trim(), isNotEmpty, reason: 'en $k');
      }
    });

    test('參數化字串的 placeholder 中英一致', () {
      for (final k in keys(zh)) {
        expect(_placeholders(en[k] as String), _placeholders(zh[k] as String),
            reason: k);
      }
    });

    test('英文資源不含中文（語言名稱與品牌字標除外）', () {
      const allow = {'settingsLanguageZhTw'};
      final cjk = RegExp(r'[一-鿿]');
      final offenders = [
        for (final k in keys(en))
          if (!allow.contains(k) && cjk.hasMatch(en[k] as String)) k,
      ];
      expect(offenders, isEmpty, reason: offenders.join(', '));
    });
  });

  group('語系解析（System Language 與回退）', () {
    Locale resolve(List<Locale> device) =>
        AppLocaleResolver.resolve(device, AppLocaleResolver.supportedLocales);

    test('任何中文 → 繁體中文（台灣）', () {
      for (final l in const [
        Locale('zh'),
        Locale('zh', 'TW'),
        Locale('zh', 'HK'),
        Locale('zh', 'CN'),
      ]) {
        expect(resolve([l]), AppLocaleResolver.zhTW, reason: '$l');
      }
    });

    test('英文 → English；不支援的語言回退 English', () {
      expect(resolve(const [Locale('en', 'GB')]), AppLocaleResolver.en);
      expect(resolve(const [Locale('ja', 'JP')]), AppLocaleResolver.en);
      expect(resolve(const []), AppLocaleResolver.en);
    });

    test('依偏好順序挑第一個支援的語言', () {
      expect(resolve(const [Locale('ja'), Locale('zh', 'TW')]),
          AppLocaleResolver.zhTW);
    });

    test('保存值相容舊版格式', () {
      expect(AppLanguage.tryParse('zh'), AppLanguage.zhTW);
      expect(AppLanguage.tryParse('zh_TW'), AppLanguage.zhTW);
      expect(AppLanguage.tryParse('English'), AppLanguage.en);
      expect(AppLanguage.tryParse('system'), AppLanguage.system);
      expect(AppLanguage.tryParse('fr'), isNull);
    });
  });

  group('AppProvider 語言偏好', () {
    test('新安裝預設跟隨系統', () async {
      SharedPreferences.setMockInitialValues({});
      final p = await AppProvider.load();
      expect(p.languagePreference, AppLanguage.system);
      expect(p.locale, isNull);
    });

    test('舊版保存的 zh / en 維持不變', () async {
      SharedPreferences.setMockInitialValues({'language': 'en'});
      expect((await AppProvider.load()).languagePreference, AppLanguage.en);
      SharedPreferences.setMockInitialValues({'language': 'zh'});
      expect((await AppProvider.load()).languagePreference, AppLanguage.zhTW);
    });

    test('重啟後保留設定', () async {
      SharedPreferences.setMockInitialValues({});
      final p = await AppProvider.load();
      for (final lang in AppLanguage.values) {
        await p.setLanguagePreference(lang);
        expect((await AppProvider.load()).languagePreference, lang);
      }
    });

    test('損壞的保存值回退跟隨系統', () async {
      SharedPreferences.setMockInitialValues({'language': '???'});
      expect((await AppProvider.load()).languagePreference, AppLanguage.system);
    });

    test('不支援的語言拋出錯誤', () async {
      SharedPreferences.setMockInitialValues({});
      final p = await AppProvider.load();
      expect(() => p.setLanguage('fr'), throwsArgumentError);
    });
  });

  group('畫面語言', () {
    testWidgets('切換語言立即生效，不需重新安裝或重啟', (tester) async {
      SharedPreferences.setMockInitialValues({'language': 'zh'});
      final provider = await AppProvider.load();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: Builder(
            builder: (context) => buildTestApp(
              const LegalPage(section: LegalSection.privacy),
              locale: context.watch<AppProvider>().locale,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('台灣通隱私權政策'), findsOneWidget);

      await provider.setLanguagePreference(AppLanguage.en);
      await tester.pumpAndSettle();
      expect(find.text('Taiwan Pass Privacy Policy'), findsOneWidget);
      expect(find.text('台灣通隱私權政策'), findsNothing);
    });

    testWidgets('System 模式依裝置語言顯示', (tester) async {
      tester.platformDispatcher.localesTestValue = const [Locale('ja', 'JP')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(buildTestApp(
        const LegalPage(section: LegalSection.terms),
        locale: null,
      ));
      await tester.pumpAndSettle();
      expect(find.text('Taiwan Pass Terms of Service'), findsOneWidget);

      tester.platformDispatcher.localesTestValue = const [Locale('zh', 'HK')];
      await tester.pumpAndSettle();
      expect(find.text('台灣通服務條款'), findsOneWidget);
    });

    testWidgets('繁中介面的 Flutter 內建元件使用繁體字', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(buildTestApp(Builder(builder: (c) {
        ctx = c;
        return const SizedBox();
      })));
      await tester.pumpAndSettle();
      // zh 預設為簡體「确定」；zh_Hant_TW 為「確定」
      expect(MaterialLocalizations.of(ctx).okButtonLabel, '確定');
    });

    testWidgets('參數化與複數字串', (tester) async {
      late AppLocalizations l10nEn;
      late AppLocalizations l10nZh;
      await tester.pumpWidget(buildTestApp(Builder(builder: (c) {
        l10nZh = c.l10n;
        return const SizedBox();
      })));
      await tester.pumpWidget(buildTestApp(Builder(builder: (c) {
        l10nEn = c.l10n;
        return const SizedBox();
      }), locale: en));

      expect(l10nEn.unitMinutes(1), '1 min');
      expect(l10nEn.unitMinutes(5), '5 min');
      expect(l10nEn.notificationCount(0), 'No notifications');
      expect(l10nEn.notificationCount(3), '3 notifications');
      expect(l10nEn.walkMinutes(1), 'About 1 min walk');
      expect(l10nZh.unitMinutes(5), '5 分鐘');
      expect(l10nZh.distanceToDestination('500 m'), '距離目的地還有 500 m');
      expect(l10nEn.distanceToDestination('500 m'), '500 m to destination');
      expect(l10nEn.busReminderSet('Taipei Main Station'),
          'Arrival reminder set: Taipei Main Station');
    });

    testWidgets('TDX 雙語資料：英文優先、沒有英文時回退中文原文', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(buildTestApp(Builder(builder: (c) {
        ctx = c;
        return const SizedBox();
      }), locale: en));
      expect(pickLocalized(ctx, zh: '臺北車站', en: 'Taipei Main Station'),
          'Taipei Main Station');
      expect(pickLocalized(ctx, zh: '臺北車站', en: ''), '臺北車站');
      expect(pickTdxName(ctx, {'Zh_tw': '市政府', 'En': null}), '市政府');
    });
  });

  group('日期、時間、單位', () {
    test('TDX 時間一律以台灣時間顯示，不受裝置時區與語言影響', () {
      final t = TaiwanTime.parseApi('2026-11-20T08:30:00+08:00')!;
      expect(t.hour, 8);
      expect(t.minute, 30);
      expect(TransitFormat.time(t), '08:30');
      // UTC 字串轉台灣時間
      expect(TaiwanTime.parseApi('2026-11-20T00:30:00Z')!.hour, 8);
      // 沒有時區的字串視為台灣時間，不轉換
      expect(TaiwanTime.parseApi('2026-11-20T08:30:00')!.hour, 8);
      expect(TaiwanTime.parseApi(''), isNull);
      expect(TaiwanTime.parseApi('not a date'), isNull);
    });

    testWidgets('距離與時長依語系格式化', (tester) async {
      late BuildContext zhCtx;
      late BuildContext enCtx;
      await tester.pumpWidget(buildTestApp(Builder(builder: (c) {
        zhCtx = c;
        return const SizedBox();
      })));
      expect(TransitFormat.distance(zhCtx, 500), '500 m');
      expect(TransitFormat.distance(zhCtx, 1234), '1.2 km');
      expect(TransitFormat.duration(zhCtx, const Duration(minutes: 65)),
          '1 小時 5 分');

      await tester.pumpWidget(buildTestApp(Builder(builder: (c) {
        enCtx = c;
        return const SizedBox();
      }), locale: en));
      expect(TransitFormat.distance(enCtx, 12345), '12.3 km');
      expect(TransitFormat.duration(enCtx, const Duration(minutes: 65)),
          '1 hr 5 min');
      expect(
          TransitFormat.duration(enCtx, const Duration(minutes: 120)), '2 hr');
      expect(TransitFormat.date(enCtx, DateTime(2026, 11, 20)),
          'Fri, Nov 20, 2026');
    });
  });

  group('英文長字串不溢出（320dp、字級 1.3）', () {
    Future<void> pumpNarrow(WidgetTester tester, Widget page) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(1.3),
        ),
        child: buildTestApp(page, locale: en),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('導覽頁每一頁', (tester) async {
      await pumpNarrow(tester, OnboardingPage(onCompleted: () async {}));
      for (var i = 0; i < 3; i++) {
        expect(tester.takeException(), isNull, reason: 'page $i');
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Get started'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('隱私權政策與服務條款', (tester) async {
      await pumpNarrow(tester, const LegalPage(section: LegalSection.privacy));
      expect(tester.takeException(), isNull);
      await pumpNarrow(tester, const LegalPage(section: LegalSection.terms));
      expect(tester.takeException(), isNull);
    });
  });
}
