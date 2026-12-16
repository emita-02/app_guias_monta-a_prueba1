import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rescate_montana/data/datasources/accelerometer_datasource.dart';
import 'package:rescate_montana/data/datasources/geolocator_datasource.dart';
import 'package:rescate_montana/data/datasources/supabase_datasource.dart';
import 'package:rescate_montana/data/models/chat_message.dart';
import 'package:rescate_montana/data/models/device_location.dart';
import 'package:rescate_montana/data/models/fall_event.dart';
import 'package:rescate_montana/features/hiker/application/hiker_operation_controller.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  test(
    'labels real readings and simulated fall detection separately',
    () async {
      final events = StreamController<AccelerometerEvent>.broadcast();
      final accelerometer = AccelerometerDatasource(
        eventStreamFactory: (_) => events.stream,
      );
      final controller = HikerOperationController(
        supabaseDatasource: _FakeSupabaseDatasource(),
        geolocatorDatasource: _FakeGeolocatorDatasource(),
        accelerometerDatasource: accelerometer,
      );

      await controller.startMonitoring();
      events.add(AccelerometerEvent(0, 0, 9.81, DateTime.now()));
      await Future<void>.delayed(Duration.zero);

      expect(controller.readingSource, 'REAL');
      expect(controller.latestAcceleration, closeTo(9.81, 0.0001));

      controller.simulateFallForTesting();
      expect(controller.readingSource, 'SIMULADA');
      expect(controller.secondsRemaining, 20);
      expect(controller.fallStatus, 'Posible caída simulada detectada');

      await controller.close();
      await events.close();
    },
  );
}

class _FakeGeolocatorDatasource implements GeolocatorDatasource {
  @override
  Stream<DeviceLocation> get locationUpdates =>
      const Stream<DeviceLocation>.empty();

  @override
  Future<DeviceLocation> getCurrentLocation() async => const DeviceLocation(
    latitude: -0.18,
    longitude: -78.47,
    accuracyMeters: 10,
  );

  @override
  Future<void> startLocationUpdates() async {}

  @override
  Future<void> stopLocationUpdates() async {}

  @override
  Future<void> dispose() async {}
}

class _FakeSupabaseDatasource implements SupabaseDatasource {
  @override
  Future<void> checkConnection() async {}

  @override
  Future<void> recordFallEvent({
    required double? latitude,
    required double? longitude,
    required double acceleration,
    required String status,
  }) async {}

  @override
  Future<void> saveLocation({required DeviceLocation location}) async {}

  @override
  Future<void> sendMessage({
    required String senderRole,
    required String content,
    String messageType = 'user',
  }) async {}

  @override
  Stream<List<FallEvent>> watchFallEvents() => const Stream.empty();

  @override
  Stream<List<DeviceLocation>> watchLocations() => const Stream.empty();

  @override
  Stream<List<ChatMessage>> watchMessages() => const Stream.empty();
}
