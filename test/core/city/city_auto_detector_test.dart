import 'dart:async';

import 'package:com.rsmn574.app/core/city/city_auto_detector.dart';
import 'package:com.rsmn574.app/core/city/city_provider.dart';
import 'package:com.rsmn574.app/core/city/city_selection_policy.dart';
import 'package:com.rsmn574.app/core/location/district_lookup_service.dart';
import 'package:com.rsmn574.app/core/location/location_models.dart';
import 'package:com.rsmn574.app/core/location/location_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeLocation implements LocationService {
  LocationResult next = LocationResult.success(fix());
  int calls = 0;
  bool? lastRequestPermission;
  Completer<void>? gate;

  static LocationFix fix({double accuracy = 20}) => LocationFix(
        latitude: 24.1618,
        longitude: 120.6469,
        accuracyMeters: accuracy,
        timestamp: DateTime.now(),
      );

  @override
  Future<LocationResult> current({
    bool requestPermission = true,
    Duration? allowLastKnown,
    Duration timeout = const Duration(seconds: 8),
    double maxAccuracyMeters = 1500,
  }) async {
    calls++;
    lastRequestPermission = requestPermission;
    if (gate != null) await gate!.future;
    return next;
  }

  @override
  Future<bool> openSettings({bool app = true}) async => true;

  @override
  Future<LocationPermissionStatus> permissionStatus() async => LocationPermissionStatus.granted;
}

class FakeDistricts implements DistrictLookupService {
  String? city = 'Taichung';
  bool fail = false;
  @override
  Future<DistrictInfo?> lookup({required double latitude, required double longitude}) async {
    if (fail) throw Exception('offline');
    return city == null ? null : DistrictInfo(cityCode: city!, district: '西屯區');
  }
}

void main() {
  late FakeLocation location;
  late FakeDistricts districts;
  late CityProvider city;
  late CityAutoDetector detector;

  Future<void> setUpWith(Map<String, Object> prefs) async {
    SharedPreferences.setMockInitialValues(prefs);
    city = await CityProvider.load();
    location = FakeLocation();
    districts = FakeDistricts();
    detector = CityAutoDetector(cityProvider: city, location: location, districts: districts);
  }

  test('different GPS city switches the saved city', () async {
    await setUpWith({CityProvider.prefsKey: '臺南市'});
    final o = await detector.detect();
    expect(o.switched, isTrue);
    expect(city.city, '臺中市');
    expect(city.citySource, CitySource.gps);
  });

  test('permission denied keeps the saved city and records the status', () async {
    await setUpWith({CityProvider.prefsKey: '臺南市'});
    location.next = const LocationResult(LocationStatus.permissionDeniedForever);
    final o = await detector.detect();
    expect(o.locationStatus, LocationStatus.permissionDeniedForever);
    expect(city.city, '臺南市');
    expect(city.locationPermissionStatus, LocationPermissionStatus.deniedForever);
  });

  test('district lookup failure (offline) keeps the city', () async {
    await setUpWith({CityProvider.prefsKey: '臺南市'});
    districts.fail = true;
    final o = await detector.detect();
    expect(o.switched, isFalse);
    expect(city.city, '臺南市');
  });

  test('GPS in an unsupported county is reported, city unchanged', () async {
    await setUpWith({CityProvider.prefsKey: '臺南市'});
    districts.city = 'Atlantis';
    final o = await detector.detect();
    expect(o.unsupportedCityCode, 'Atlantis');
    expect(city.city, '臺南市');
  });

  test('concurrent detections share one location request', () async {
    await setUpWith({});
    location.gate = Completer<void>();
    final a = detector.detect();
    final b = detector.detect();
    location.gate!.complete();
    await Future.wait([a, b]);
    expect(location.calls, 1);
  });

  test('background detection never prompts for permission', () async {
    await setUpWith({});
    await detector.detect();
    expect(location.lastRequestPermission, isFalse);
  });

  test('long background releases the manual lock and re-detects', () async {
    await setUpWith({});
    await city.setCity('臺南市');
    detector.onAppForeground(const Duration(minutes: 2));
    await pumpEventQueue();
    expect(location.calls, 0, reason: 'short absence does not re-detect');
    expect(city.city, '臺南市');

    detector.onAppForeground(const Duration(minutes: 40));
    await pumpEventQueue();
    expect(location.calls, 1);
    expect(city.isManualLockActive, isFalse);
    expect(city.city, '臺中市');
  });
}
