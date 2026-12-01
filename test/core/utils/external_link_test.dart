import 'package:com.rsmn574.app/core/utils/external_link.dart';
import 'package:com.rsmn574.app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
// url_launcher 的平台介面（url_launcher 的相依）；只在測試中替換平台實作。
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/link.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _FakeLauncher extends UrlLauncherPlatform {
  _FakeLauncher(this.behaviour);
  final Object behaviour; // bool：回傳值；Exception：丟出
  final List<String> opened = [];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    opened.add(url);
    final b = behaviour;
    if (b is Exception) throw b;
    return b as bool;
  }
}

Widget _host(void Function(BuildContext) onTap) => MaterialApp(
      locale: const Locale('zh'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('zh'), Locale('en')],
      home: Scaffold(body: Builder(builder: (c) => TextButton(onPressed: () => onTap(c), child: const Text('open')))),
    );

void main() {
  final original = UrlLauncherPlatform.instance;
  tearDown(() => UrlLauncherPlatform.instance = original);

  for (final (name, behaviour, expectSnack) in [
    ('opened → no message', true, false),
    ('platform returns false → message', false, true),
    ('platform throws PlatformException → message, no unhandled exception', PlatformException(code: 'null-error'), true),
  ]) {
    testWidgets(name, (tester) async {
      final fake = _FakeLauncher(behaviour);
      UrlLauncherPlatform.instance = fake;
      bool? result;
      await tester.pumpWidget(_host((c) async => result = await openExternalLink(c, Uri.parse('https://github.com/RSMN574/APP/issues'))));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(fake.opened, ['https://github.com/RSMN574/APP/issues']);
      expect(result, !expectSnack);
      expect(find.text('無法開啟連結，請稍後再試。'), expectSnack ? findsOneWidget : findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
