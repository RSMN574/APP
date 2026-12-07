import 'package:com.rsmn574.app/const/regular_class.dart';
import 'package:com.rsmn574.app/core/city/city_selection_policy.dart';
import 'package:com.rsmn574.app/core/city/taiwan_city.dart';
import 'package:com.rsmn574.app/core/location/location_models.dart';
import 'package:com.rsmn574.app/core/utils/convert.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('TaiwanCity catalog', () {
    test('contains 22 unique cities', () {
      expect(TaiwanCity.all, hasLength(22));
      expect(TaiwanCity.all.map((c) => c.tdxCityName).toSet(), hasLength(22));
      expect(TaiwanCity.all.map((c) => c.authorityCode).toSet(), hasLength(22));
    });

    test('every spelling round-trips to the same city', () {
      for (final city in TaiwanCity.all) {
        for (final spelling in [
          city.cityNameZh,
          city.cityNameZh.replaceAll('臺', '台'),
          city.tdxCityName,
          city.authorityCode,
          city.cityNameEn,
          city.cityNameEn.toUpperCase(),
          ' ${city.tdxCityName} ',
        ]) {
          expect(TaiwanCity.tryParse(spelling), same(city), reason: spelling);
        }
      }
    });

    test('real TDX GeoLocating values are recognised (QA B04)', () {
      expect(TaiwanCity.tryParse('HsinchuCounty')!.cityNameZh, '新竹縣');
      expect(TaiwanCity.tryParse('NewTaipei')!.cityNameZh, '新北市');
      expect(TaiwanCity.tryParse('ChiayiCounty')!.cityNameZh, '嘉義縣');
      expect(TaiwanCity.tryParse('Chiayi')!.cityNameZh, '嘉義市');
    });

    test('invalid values return null', () {
      for (final v in [null, '', '   ', 'Unknown city', 'Tokyo', '火星市']) {
        expect(TaiwanCity.tryParse(v), isNull, reason: '$v');
      }
    });
  });

  group('TaiwanCity single source & fixed order', () {
    const expectedOrder = [
      '基隆市',
      '臺北市',
      '新北市',
      '桃園市',
      '新竹市',
      '新竹縣',
      '苗栗縣',
      '臺中市',
      '彰化縣',
      '南投縣',
      '雲林縣',
      '嘉義市',
      '嘉義縣',
      '臺南市',
      '高雄市',
      '屏東縣',
      '宜蘭縣',
      '花蓮縣',
      '臺東縣',
      '澎湖縣',
      '金門縣',
      '連江縣',
    ];

    test('all follows the required order and sortOrder is 1..22', () {
      expect(TaiwanCity.all.map((c) => c.cityNameZh), expectedOrder);
      expect(TaiwanCity.all.map((c) => c.sortOrder),
          List.generate(22, (i) => i + 1));
      expect(TaiwanCity.enabled.map((c) => c.cityNameZh), expectedOrder);
    });

    test('every city has all spec fields filled and unique codes', () {
      for (final c in TaiwanCity.all) {
        expect(c.cityCode, matches(RegExp(r'^[A-Z]{3}$')),
            reason: c.cityNameZh);
        expect(c.authorityCode, c.cityCode, reason: c.cityNameZh);
        expect(c.cityNameEn, isNotEmpty);
        expect(c.tdxCityName, matches(RegExp(r'^[A-Za-z]+$')));
        expect(c.isEnabled, isTrue);
      }
      expect(TaiwanCity.all.map((c) => c.cityCode).toSet(), hasLength(22));
      expect(TaiwanCity.all.map((c) => c.cityNameEn).toSet(), hasLength(22));
    });

    test(
        'supporting() keeps the fixed order and matches the documented sources',
        () {
      List<String> zh(CityTransportType t) =>
          [for (final c in TaiwanCity.supporting(t)) c.cityNameZh];
      expect(zh(CityTransportType.bus),
          ['基隆市', '臺北市', '新北市', '桃園市', '新竹市', '臺中市', '臺南市', '高雄市']);
      expect(zh(CityTransportType.metro), ['臺北市', '新北市', '桃園市', '臺中市', '高雄市']);
      final all = [for (final c in TaiwanCity.all) c.cityNameZh];
      // TDX 實測：新北沒有路外停車場資料、連江沒有充電站資料。
      expect(zh(CityTransportType.parking), [...all]..remove('新北市'));
      expect(zh(CityTransportType.evCharging), [...all]..remove('連江縣'));
    });

    test('sortByOrder sorts any spelling and keeps unknown items last', () {
      expect(
        TaiwanCity.sortByOrder(
            ['Kaohsiung', '外星', 'TPE', '台中市', 'Keelung'], (s) => s),
        ['Keelung', 'TPE', '台中市', 'Kaohsiung', '外星'],
      );
    });

    test(
        'localizedCityName covers counties missing from the old tables (HSQ / CYQ)',
        () {
      expect(localizedCityName('HSQ', isEnglish: true), 'Hsinchu County');
      expect(localizedCityName('HSQ', isEnglish: false), '新竹縣');
      expect(localizedCityName('CYQ', isEnglish: false), '嘉義縣');
      expect(localizedCityName('NewTaipei', isEnglish: true), 'New Taipei');
      expect(localizedCityName('all', isEnglish: false), '全部');
      expect(localizedCityName('InterCity', isEnglish: true), 'Intercity bus');
      expect(localizedCityName('Atlantis', isEnglish: true), 'Atlantis');
    });

    test('convertCityCode keeps legacy lowercase / alias inputs', () {
      expect(convertCityCode('miaoli'), 'MIA');
      expect(convertCityCode('taichung'), 'TXG');
      expect(convertCityCode(' HsinchuCounty '), 'HSQ');
      expect(convertCityCode('xyz'), 'XYZ');
      expect(convertCityCode(''), '');
    });
  });

  group('legacy converters', () {
    test('cityNameConverter converts both ways', () {
      expect(cityNameConverter('臺中市'), 'Taichung');
      expect(cityNameConverter('新竹縣'), 'HsinchuCounty');
      expect(cityNameConverter('HsinchuCounty'), '新竹縣');
      expect(cityNameConverter('Hsinchu County'), '新竹縣');
      expect(cityNameConverter('New Taipei'), '新北市');
      expect(cityNameConverter('nowhere'), 'Unknown city');
    });

    test('YouBike AuthorityID is correct for every city (QA B05)', () {
      expect(convertCityCode(cityNameConverter('新北市')), 'NWT');
      expect(convertCityCode(cityNameConverter('新竹市')), 'HSZ');
      expect(convertCityCode(cityNameConverter('新竹縣')), 'HSQ');
      expect(convertCityCode(cityNameConverter('嘉義市')), 'CYI');
      expect(convertCityCode(cityNameConverter('臺中市')), 'TXG');
      expect(convertCityCode('TXG'), 'TXG');
      for (final city in TaiwanCity.all) {
        expect(convertCityCode(cityNameConverter(city.cityNameZh)),
            city.authorityCode,
            reason: city.cityNameZh);
      }
    });
  });

  group('CityProvider persistence', () {
    test('first launch uses the default city', () async {
      SharedPreferences.setMockInitialValues({});
      final p = await CityProvider.load();
      expect(p.city, TaiwanCity.defaultCity.cityNameZh);
      expect(p.hasUserSelection, isFalse);
    });

    test('restart restores the last selected city', () async {
      SharedPreferences.setMockInitialValues({});
      final first = await CityProvider.load();
      expect(await first.setCity('臺中市'), isTrue);

      final restarted = await CityProvider.load();
      expect(restarted.city, '臺中市');
      expect(restarted.tdxCode, 'Taichung');
      expect(restarted.hasUserSelection, isTrue);
    });

    test('accepts other spellings but stores the canonical name', () async {
      SharedPreferences.setMockInitialValues({});
      final p = await CityProvider.load();
      await p.setCity('HsinchuCounty');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(CityProvider.prefsKey), '新竹縣');
    });

    test('corrupted or unknown stored values fall back safely', () async {
      for (final bad in <Object>['Unknown city', '', 42, true]) {
        SharedPreferences.setMockInitialValues({CityProvider.prefsKey: bad});
        final p = await CityProvider.load();
        expect(p.city, TaiwanCity.defaultCity.cityNameZh, reason: '$bad');
        expect(p.hasUserSelection, isFalse);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.containsKey(CityProvider.prefsKey), isFalse,
            reason: 'corrupted value is cleared');
      }
    });

    test('cleared app data behaves like a fresh install', () async {
      SharedPreferences.setMockInitialValues({CityProvider.prefsKey: '高雄市'});
      expect((await CityProvider.load()).city, '高雄市');
      SharedPreferences.setMockInitialValues({});
      expect(
          (await CityProvider.load()).city, TaiwanCity.defaultCity.cityNameZh);
    });

    test('invalid selections are ignored and not persisted', () async {
      SharedPreferences.setMockInitialValues({});
      final p = await CityProvider.load();
      var notified = 0;
      p.addListener(() => notified++);
      expect(await p.setCity('Unknown city'), isFalse);
      expect(p.city, TaiwanCity.defaultCity.cityNameZh);
      expect(notified, 0);
    });

    // 2026-11 規則變更：GPS 偵測到不同城市（且通過穩定判斷）時更新並保存；
    // 手動選擇只在本次使用期間（手動鎖定）優先。舊規則「GPS 永不覆蓋上次選擇」
    // （QA B06）已依需求取代，詳見 CitySelectionPolicy。
    test('GPS city different from the saved city switches and persists',
        () async {
      SharedPreferences.setMockInitialValues({CityProvider.prefsKey: '臺南市'});
      final p = await CityProvider.load();
      expect(p.citySource, CitySource.saved);
      final d = p.applyDetection(CityDetection(city: taichung, fix: _fix(50)));
      expect(d.shouldSwitch, isTrue);
      expect(p.city, '臺中市');
      expect(p.citySource, CitySource.gps);
      await pumpEventQueue();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(CityProvider.prefsKey), '臺中市');
    });

    test('same GPS city keeps the saved city without notifying a switch',
        () async {
      SharedPreferences.setMockInitialValues({CityProvider.prefsKey: '臺中市'});
      final p = await CityProvider.load();
      final d = p.applyDetection(CityDetection(city: taichung, fix: _fix(50)));
      expect(d.reason, CityDecisionReason.sameCity);
      expect(p.city, '臺中市');
      expect(p.gpsDetectedCity, taichung);
    });

    test('manual choice wins for the session, released after long background',
        () async {
      SharedPreferences.setMockInitialValues({});
      final p = await CityProvider.load();
      await p.setCity('臺南市');
      expect(p.isManualLockActive, isTrue);
      expect(
          p.applyDetection(CityDetection(city: taichung, fix: _fix(30))).reason,
          CityDecisionReason.manualLock);
      expect(p.city, '臺南市');
      p.handleForeground(const Duration(minutes: 5));
      expect(p.isManualLockActive, isTrue,
          reason: 'short background keeps the lock');
      p.handleForeground(const Duration(minutes: 31));
      expect(p.isManualLockActive, isFalse);
      expect(
          p
              .applyDetection(CityDetection(city: taichung, fix: _fix(30)))
              .shouldSwitch,
          isTrue);
    });

    test('auto-detect disabled records the GPS city but never switches',
        () async {
      SharedPreferences.setMockInitialValues(
          {CityProvider.autoDetectKey: false});
      final p = await CityProvider.load();
      expect(p.isAutoDetectEnabled, isFalse);
      final d = p.applyDetection(CityDetection(city: taichung, fix: _fix(20)));
      expect(d.reason, CityDecisionReason.autoDetectDisabled);
      expect(p.gpsDetectedCity, taichung);
      expect(p.city, TaiwanCity.defaultCity.cityNameZh);
    });

    test('location failure keeps the current city', () async {
      SharedPreferences.setMockInitialValues({CityProvider.prefsKey: '高雄市'});
      final p = await CityProvider.load();
      p.recordLocationFailure(LocationPermissionStatus.deniedForever);
      expect(p.city, '高雄市');
      expect(
          p.locationPermissionStatus, LocationPermissionStatus.deniedForever);
    });
  });

  group('CitySelectionPolicy stability near borders', () {
    const policy = CitySelectionPolicy();
    final now = DateTime(2026, 11, 23, 9);
    final taipei = TaiwanCity.taipei;
    final newTaipei = TaiwanCity.tryParse('NewTaipei')!;

    CityDecision eval(LocationFix fix,
            {PendingCity? pending, bool manual = false, bool auto = true}) =>
        policy.evaluate(
          current: taipei,
          detection: CityDetection(city: newTaipei, fix: fix),
          autoDetectEnabled: auto,
          manualLock: manual,
          pending: pending,
          now: now,
        );

    test('a precise fresh fix switches immediately', () {
      expect(eval(_fix(80, at: now)).shouldSwitch, isTrue);
    });

    test('a coarse fix needs two consecutive agreeing detections', () {
      final first = eval(_fix(900, at: now));
      expect(first.shouldSwitch, isFalse);
      expect(first.reason, CityDecisionReason.awaitingConfirmation);
      expect(first.pending!.count, 1);
      final second = eval(_fix(900, at: now), pending: first.pending);
      expect(second.shouldSwitch, isTrue);
    });

    test('a detection back in the current city cancels the pending switch', () {
      final first = eval(_fix(900, at: now));
      final back = policy.evaluate(
        current: taipei,
        detection: CityDetection(city: taipei, fix: _fix(900, at: now)),
        autoDetectEnabled: true,
        manualLock: false,
        pending: first.pending,
        now: now,
      );
      expect(back.reason, CityDecisionReason.sameCity);
      expect(back.pending, isNull,
          reason: 'oscillating at the border never accumulates');
    });

    test('inaccurate or stale fixes are ignored', () {
      expect(eval(_fix(5000, at: now)).reason, CityDecisionReason.inaccurate);
      expect(
          eval(_fix(50,
                  at: now.subtract(const Duration(minutes: 30)),
                  lastKnown: true))
              .reason,
          CityDecisionReason.stale);
    });

    test('a precise but cached last-known fix still needs confirmation', () {
      final d = eval(_fix(50,
          at: now.subtract(const Duration(minutes: 2)), lastKnown: true));
      expect(d.shouldSwitch, isFalse);
      expect(d.reason, CityDecisionReason.awaitingConfirmation);
    });
  });
}

final taichung = TaiwanCity.tryParse('Taichung')!;

LocationFix _fix(double accuracy, {DateTime? at, bool lastKnown = false}) =>
    LocationFix(
      latitude: 24.16,
      longitude: 120.64,
      accuracyMeters: accuracy,
      timestamp: at ?? DateTime.now(),
      isLastKnown: lastKnown,
    );
