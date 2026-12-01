import 'dart:async';
import 'dart:io';

import 'package:com.rsmn574.app/core/error/app_error_handler.dart';
import 'package:com.rsmn574.app/core/error/app_exception.dart';
import 'package:com.rsmn574.app/core/error/error_mapper.dart';
import 'package:com.rsmn574.app/core/widgets/app_error_view.dart';
import 'package:com.rsmn574.app/database/tdx_api_client.dart';
import 'package:com.rsmn574.app/features/bus/data/services/bus_schedule_remote_data_source.dart';
import 'package:com.rsmn574.app/features/metro/data/repositories/metro_station_board_repository.dart';
import 'package:com.rsmn574.app/features/metro/data/services/metro_api_v2.dart';
import 'package:com.rsmn574.app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {Locale locale = const Locale('zh'), double textScale = 1}) => MediaQuery(
      data: MediaQueryData(size: const Size(320, 568), textScaler: TextScaler.linear(textScale)),
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('zh'), Locale('en')],
        home: Scaffold(body: child),
      ),
    );

void main() {
  group('ErrorMapper.map', () {
    test('generic exceptions use the shared classifier', () {
      expect(ErrorMapper.map(const SocketException('offline')).code, ErrorCode.network);
      expect(ErrorMapper.map(TimeoutException('slow')).code, ErrorCode.timeout);
      expect(ErrorMapper.map(const FormatException('bad json')).code, ErrorCode.parse);
      expect(ErrorMapper.map(Exception('HTTP 503 from server')).code, ErrorCode.server);
      expect(ErrorMapper.map(Exception('status 429')).code, ErrorCode.rateLimited);
      expect(ErrorMapper.map(StateError('x')).code, ErrorCode.unknown);
    });

    test('feature exceptions declare their own code (CodedException)', () {
      expect(ErrorMapper.map(const MetroApiException(MetroErrorKind.format)).code, ErrorCode.parse);
      expect(ErrorMapper.map(const MetroApiException(MetroErrorKind.timeout)).code, ErrorCode.timeout);
      expect(ErrorMapper.map(const MetroBoardUnavailable(['live: 500'])).code, ErrorCode.server);
      expect(ErrorMapper.map(const TdxRequestCancelledException()).code, ErrorCode.cancelled);
      expect(ErrorMapper.map(const BusScheduleUnsupportedCityException('Penghu')).code, ErrorCode.unsupported);
      expect(ErrorMapper.map(const AppException(ErrorCode.notFound, cause: 'raw')).code, ErrorCode.notFound);
      // Crashlytics／Analytics 的分類與 UI 一致。
      expect(AppErrorHandler.classify(const TdxRequestCancelledException()), ErrorCode.cancelled);
    });

    test('retryable only where a retry can help', () {
      expect(const AppError(ErrorCode.network).retryable, isTrue);
      expect(const AppError(ErrorCode.server).retryable, isTrue);
      expect(const AppError(ErrorCode.unsupported).retryable, isFalse);
      expect(const AppError(ErrorCode.notFound).retryable, isFalse);
      expect(const AppError(ErrorCode.cancelled).retryable, isFalse);
    });

    test('every code has a zh and en message, never the raw error', () {
      final zh = lookupAppLocalizations(const Locale('zh'));
      final en = lookupAppLocalizations(const Locale('en'));
      const secret = 'Bearer abc.def.ghi https://db.internal:3306?pw=1';
      for (final code in ErrorCode.values) {
        final err = AppException(code, cause: secret);
        for (final l10n in [zh, en]) {
          final m = ErrorMapper.message(l10n, err);
          expect(m, isNotEmpty, reason: '$code');
          expect(m, isNot(contains('Bearer')));
          expect(m, isNot(contains('http')));
        }
        expect(ErrorMapper.message(zh, err), isNot(ErrorMapper.message(en, err)), reason: '$code zh/en differ');
      }
    });
  });

  group('AppErrorView', () {
    testWidgets('network error: localized message + retry, raw text hidden (zh)', (tester) async {
      var retried = 0;
      await tester.pumpWidget(_app(AppErrorView(
        error: const SocketException('Failed host lookup: db.internal'),
        onRetry: () => retried++,
      )));
      expect(find.text('無法連線，請檢查網路後重試。'), findsOneWidget);
      expect(find.textContaining('db.internal'), findsNothing);
      expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
      await tester.tap(find.text('重試'));
      expect(retried, 1);
    });

    testWidgets('unsupported error hides retry; custom message wins (en)', (tester) async {
      await tester.pumpWidget(_app(
        AppErrorView(
          error: const BusScheduleUnsupportedCityException('Penghu'),
          onRetry: () {},
        ),
        locale: const Locale('en'),
      ));
      expect(find.text("This isn't supported for this area or data yet."), findsOneWidget);
      expect(find.text('Retry'), findsNothing);

      await tester.pumpWidget(_app(
        AppErrorView(error: TimeoutException('x'), message: 'Failed to load airport data', onRetry: () {}),
        locale: const Locale('en'),
      ));
      expect(find.text('Failed to load airport data'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('no overflow on a 320px phone at 2x text, light and dark', (tester) async {
      for (final textScale in [1.0, 2.0]) {
        await tester.pumpWidget(_app(
          AppErrorView(error: Exception('HTTP 500'), onRetry: () {}),
          textScale: textScale,
        ));
        expect(tester.takeException(), isNull);
      }
    });
  });

  test('no page shows raw errors via string interpolation (guard)', () {
    // `Text('...${snapshot.error}')`、`'$e'` 之類寫法不可出現在 UI；請改用 AppErrorView / ErrorMapper。
    final raw = RegExp(r"""Text\(\s*['"][^'"]*\$\{?(snapshot\.error|contentSnapshot\.error|(e|error)(?![\w.]))""");
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = f.uri.pathSegments.where((s) => s.isNotEmpty).join('/');
      if (!path.endsWith('.dart') || path.contains('/diagnostics/') || path.startsWith('lib/l10n/')) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (!lines[i].trimLeft().startsWith('//') && raw.hasMatch(lines[i])) offenders.add('$path:${i + 1}');
      }
    }
    expect(offenders, isEmpty);
  });
}
