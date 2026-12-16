import 'package:flutter_test/flutter_test.dart';
import 'package:rescate_montana/data/models/accelerometer_reading.dart';
import 'package:rescate_montana/features/hiker/domain/services/fall_detector.dart';

void main() {
  test('detects an impact after the configured free-fall duration', () {
    final detector = FallDetector();
    final start = DateTime.utc(2026);

    expect(
      detector.addReading(
        AccelerometerReading(x: 0, y: 0, z: 0.5, timestamp: start),
      ),
      isNull,
    );
    expect(
      detector.addReading(
        AccelerometerReading(
          x: 0,
          y: 0,
          z: 0.5,
          timestamp: start.add(const Duration(milliseconds: 350)),
        ),
      ),
      isNull,
    );
    expect(
      detector.addReading(
        AccelerometerReading(
          x: 0,
          y: 0,
          z: 25,
          timestamp: start.add(const Duration(milliseconds: 800)),
        ),
      ),
      25,
    );
  });

  test('ignores an impact before the minimum free-fall duration', () {
    final detector = FallDetector();
    final start = DateTime.utc(2026);

    detector.addReading(
      AccelerometerReading(x: 0, y: 0, z: 0.5, timestamp: start),
    );

    expect(
      detector.addReading(
        AccelerometerReading(
          x: 0,
          y: 0,
          z: 25,
          timestamp: start.add(const Duration(milliseconds: 200)),
        ),
      ),
      isNull,
    );
  });

  test('requires free fall to continue through the minimum duration', () {
    final detector = FallDetector();
    final start = DateTime.utc(2026);

    detector.addReading(
      AccelerometerReading(x: 0, y: 0, z: 0.5, timestamp: start),
    );
    detector.addReading(
      AccelerometerReading(
        x: 0,
        y: 0,
        z: 9.81,
        timestamp: start.add(const Duration(milliseconds: 200)),
      ),
    );

    expect(
      detector.addReading(
        AccelerometerReading(
          x: 0,
          y: 0,
          z: 25,
          timestamp: start.add(const Duration(milliseconds: 800)),
        ),
      ),
      isNull,
    );
  });

  test('ignores sub-threshold impacts and impacts outside the window', () {
    final detector = FallDetector();
    final start = DateTime.utc(2026);

    detector.addReading(
      AccelerometerReading(x: 0, y: 0, z: 0.5, timestamp: start),
    );
    expect(
      detector.addReading(
        AccelerometerReading(
          x: 0,
          y: 0,
          z: 19.9,
          timestamp: start.add(const Duration(milliseconds: 350)),
        ),
      ),
      isNull,
    );
    expect(
      detector.addReading(
        AccelerometerReading(
          x: 0,
          y: 0,
          z: 25,
          timestamp: start.add(const Duration(seconds: 3)),
        ),
      ),
      isNull,
    );
  });
}
