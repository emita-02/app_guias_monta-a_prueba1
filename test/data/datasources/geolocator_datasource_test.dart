import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:rescate_montana/data/datasources/geolocator_datasource.dart';
import 'package:rescate_montana/data/models/device_location.dart';

void main() {
  late _FakeGeolocatorPlatform platform;
  late GeolocatorDatasource datasource;

  setUp(() {
    platform = _FakeGeolocatorPlatform();
    datasource = GeolocatorDatasource(geolocatorPlatform: platform);
  });

  tearDown(() async {
    await datasource.dispose();
    await platform.dispose();
  });

  test('requests permission and returns coordinates with accuracy', () async {
    platform.permission = LocationPermission.denied;
    platform.requestedPermission = LocationPermission.whileInUse;

    final location = await datasource.getCurrentLocation();

    expect(platform.permissionRequestCount, 1);
    expect(location.latitude, -0.1807);
    expect(location.longitude, -78.4678);
    expect(location.accuracyMeters, 8.5);
  });

  test('reports a denied permission', () async {
    platform.permission = LocationPermission.denied;
    platform.requestedPermission = LocationPermission.denied;

    await expectLater(
      datasource.getCurrentLocation(),
      throwsA(isA<LocationPermissionDeniedException>()),
    );
  });

  test(
    'reports a permanently denied permission without requesting again',
    () async {
      platform.permission = LocationPermission.deniedForever;

      await expectLater(
        datasource.getCurrentLocation(),
        throwsA(isA<LocationPermissionDeniedForeverException>()),
      );
      expect(platform.permissionRequestCount, 0);
    },
  );

  test('reports disabled location services', () async {
    platform.servicesEnabled = false;

    await expectLater(
      datasource.getCurrentLocation(),
      throwsA(isA<LocationServicesDisabledException>()),
    );
  });

  test('stops forwarding location updates when requested', () async {
    final locations = <DeviceLocation>[];
    final listener = datasource.locationUpdates.listen(locations.add);
    await datasource.startLocationUpdates();

    platform.emitPosition();
    await Future<void>.delayed(Duration.zero);
    await datasource.stopLocationUpdates();
    platform.emitPosition();
    await Future<void>.delayed(Duration.zero);

    expect(locations, hasLength(1));
    expect(locations.single.latitude, -0.1807);
    expect(locations.single.longitude, -78.4678);
    expect(locations.single.accuracyMeters, 8.5);
    expect(platform.streamCancelCount, 1);
    await listener.cancel();
  });
}

class _FakeGeolocatorPlatform extends GeolocatorPlatform {
  LocationPermission permission = LocationPermission.whileInUse;
  LocationPermission requestedPermission = LocationPermission.whileInUse;
  bool servicesEnabled = true;
  int permissionRequestCount = 0;
  int streamCancelCount = 0;

  late final StreamController<Position> _positions =
      StreamController<Position>.broadcast(onCancel: () => streamCancelCount++);

  @override
  Future<bool> isLocationServiceEnabled() async => servicesEnabled;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    permissionRequestCount++;
    return requestedPermission;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    return _position;
  }

  @override
  Stream<Position> getPositionStream({LocationSettings? locationSettings}) {
    return _positions.stream;
  }

  void emitPosition() => _positions.add(_position);

  Future<void> dispose() => _positions.close();

  static final _position = Position(
    latitude: -0.1807,
    longitude: -78.4678,
    timestamp: DateTime.utc(2026),
    accuracy: 8.5,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}
