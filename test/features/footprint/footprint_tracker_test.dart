import 'package:com.rsmn574.app/core/lifecycle/lifecycle_coordinator.dart';
import 'package:com.rsmn574.app/core/location/district_lookup_service.dart';
import 'package:com.rsmn574.app/core/location/location_models.dart';
import 'package:com.rsmn574.app/core/location/location_service.dart';
import 'package:com.rsmn574.app/features/footprint/data/repositories/footprint_repository.dart';
import 'package:com.rsmn574.app/features/footprint/data/state/footprint_tracker.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'footprint_test_support.dart';

class _FakeLocation implements LocationService {
  LocationPermissionStatus permission = LocationPermissionStatus.granted;
  int currentCalls = 0;
  bool? lastRequestPermission;

  @override
  Future<LocationResult> current({
    bool requestPermission = true,
    Duration? allowLastKnown,
    Duration timeout = const Duration(seconds: 8),
    double maxAccuracyMeters = 1500,
  }) async {
    currentCalls++;
    lastRequestPermission = requestPermission;
    return LocationResult.success(
      LocationFix(
          latitude: 24.1618,
          longitude: 120.6469,
          accuracyMeters: 10,
          timestamp: DateTime(2026)),
    );
  }

  @override
  Future<LocationPermissionStatus> permissionStatus() async => permission;

  @override
  Future<bool> openSettings({bool app = true}) async => true;
}

class _FakeDistricts implements DistrictLookupService {
  int calls = 0;
  bool fail = false;
  String town = '西屯區';

  @override
  Future<DistrictInfo?> lookup(
      {required double latitude, required double longitude}) async {
    calls++;
    if (fail) throw Exception('offline');
    return DistrictInfo(
        cityCode: 'Taichung',
        cityName: '臺中市',
        district: town,
        townCode: '66000060');
  }
}

void main() {
  late ValueNotifier<({double latitude, double longitude})> position;
  late _FakeLocation location;
  late _FakeDistricts districts;
  late MemoryFootprintStore store;
  late FootprintRepository repo;
  late TestClock clock;
  late LifecycleCoordinator lifecycle;
  late FootprintTracker tracker;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    position = ValueNotifier((latitude: 0, longitude: 0));
    location = _FakeLocation();
    districts = _FakeDistricts();
    store = MemoryFootprintStore();
    clock = TestClock(DateTime(2026, 12, 9, 8));
    repo = FootprintRepository(
        store: store, cloud: FakeFootprintCloud.new, clock: clock.call);
    lifecycle = LifecycleCoordinator(listen: false, clock: clock.call);
    tracker = FootprintTracker(
      locationChanges: position,
      readLocation: () => position.value,
      location: location,
      districts: districts,
      repository: repo,
      lifecycle: lifecycle,
      clock: clock.call,
    )..start();
  });

  tearDown(() {
    tracker.dispose();
    repo.dispose();
  });

  Future<void> moveTo(double lat, double lng) async {
    position.value = (latitude: lat, longitude: lng);
    await tracker.pending;
  }

  test(
      'a GPS fix in the foreground checks in the district (no coordinates stored)',
      () async {
    await moveTo(24.1618, 120.6469);
    expect(districts.calls, 1);
    expect(store.checkIns.keys, ['Taichung|西屯區']);
    expect(store.checkIns.values.single.townCode, '66000060');
    expect(lifecycle.participantCount, 1);
  });

  test('(0,0) placeholder before the first fix is ignored', () async {
    await moveTo(0, 0);
    expect(districts.calls, 0);
  });

  test('rate limit: small moves and quick repeats do not query again',
      () async {
    await moveTo(24.1618, 120.6469);
    clock.advance(const Duration(minutes: 5));
    await moveTo(24.1630, 120.6470); // ~130 m
    expect(districts.calls, 1);

    await moveTo(24.2000, 120.6469); // 遠、且距離上次查詢已 5 分鐘
    expect(districts.calls, 2);

    clock.advance(const Duration(seconds: 10));
    await moveTo(24.3000, 120.6469); // 遠，但距離上次查詢不到 1 分鐘
    expect(districts.calls, 2);

    clock.advance(const Duration(minutes: 1));
    await moveTo(24.3000, 120.6470);
    expect(districts.calls, 3);
  });

  test('no permission → no query; the tracker never requests permission',
      () async {
    location.permission = LocationPermissionStatus.denied;
    await moveTo(24.1618, 120.6469);
    expect(districts.calls, 0);
    expect(location.lastRequestPermission, isNot(true));
  });

  test('auto check-in turned off → no query', () async {
    await repo.setAutoCheckIn(false);
    await moveTo(24.1618, 120.6469);
    expect(districts.calls, 0);
  });

  test('background: location updates are ignored until foreground', () async {
    lifecycle.handleStateChange(AppLifecycleState.paused);
    await moveTo(24.1618, 120.6469);
    expect(districts.calls, 0);
    lifecycle.handleStateChange(AppLifecycleState.resumed);
    await moveTo(24.3000, 120.6469);
    expect(districts.calls, 1);
  });

  test('lookup failure is not recorded and is retried on the next fix',
      () async {
    districts.fail = true;
    await moveTo(24.1618, 120.6469);
    expect(store.checkIns, isEmpty);
    districts.fail = false;
    clock.advance(const Duration(minutes: 1));
    await moveTo(24.1619, 120.6469); // 同一點：上次失敗不算「已查詢過的點」
    expect(districts.calls, 2);
    expect(store.checkIns, hasLength(1));
  });

  test('dispose stops listening and unregisters from the lifecycle', () async {
    tracker.dispose();
    expect(lifecycle.participantCount, 0);
    position.value = (latitude: 24.1618, longitude: 120.6469);
    await Future<void>.delayed(Duration.zero);
    expect(districts.calls, 0);
    tracker.start();
    expect(lifecycle.participantCount, 0, reason: 'dispose 之後 start 不做事');
  });
}
