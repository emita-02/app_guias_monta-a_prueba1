import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rescate_montana/data/datasources/accelerometer_datasource.dart';
import 'package:rescate_montana/data/models/accelerometer_reading.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  test('preserves all axes and calculates magnitude including gravity', () {
    final reading = AccelerometerReading(
      x: 0,
      y: 0,
      z: 9.81,
      timestamp: DateTime.utc(2026),
    );

    expect(reading.x, 0);
    expect(reading.y, 0);
    expect(reading.z, 9.81);
    expect(reading.magnitudeMetersPerSecondSquared, closeTo(9.81, 0.0001));
  });

  test(
    'starts once, forwards readings, and cancels the sensor stream',
    () async {
      var startCount = 0;
      var cancelCount = 0;
      final events = StreamController<AccelerometerEvent>.broadcast(
        onListen: () => startCount++,
        onCancel: () => cancelCount++,
      );
      final datasource = AccelerometerDatasource(
        eventStreamFactory: (_) => events.stream,
      );
      final readings = <AccelerometerReading>[];
      final listener = datasource.readings.listen(readings.add);

      datasource.startListening();
      datasource.startListening();
      events.add(AccelerometerEvent(3, 4, 12, DateTime.utc(2026)));
      await Future<void>.delayed(Duration.zero);
      await datasource.stopListening();
      events.add(AccelerometerEvent(0, 0, 9.81, DateTime.utc(2026)));
      await Future<void>.delayed(Duration.zero);

      expect(startCount, 1);
      expect(cancelCount, 1);
      expect(readings, hasLength(1));
      expect(readings.single.x, 3);
      expect(readings.single.y, 4);
      expect(readings.single.z, 12);
      expect(readings.single.magnitudeMetersPerSecondSquared, 13);

      await listener.cancel();
      await datasource.dispose();
      await events.close();
    },
  );

  test('forwards sensor errors to the readings stream', () async {
    final events = StreamController<AccelerometerEvent>.broadcast();
    final datasource = AccelerometerDatasource(
      eventStreamFactory: (_) => events.stream,
    );
    final errors = <Object>[];
    final listener = datasource.readings.listen((_) {}, onError: errors.add);

    datasource.startListening();
    events.addError(StateError('sensor unavailable'));
    await Future<void>.delayed(Duration.zero);

    expect(errors, hasLength(1));
    expect(errors.single, isA<StateError>());

    await datasource.stopListening();
    await listener.cancel();
    await datasource.dispose();
    await events.close();
  });
}
