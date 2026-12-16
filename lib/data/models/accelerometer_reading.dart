import 'dart:math';

class AccelerometerReading {
  const AccelerometerReading({
    required this.x,
    required this.y,
    required this.z,
    required this.timestamp,
  });

  final double x;
  final double y;
  final double z;
  final DateTime timestamp;

  double get magnitudeMetersPerSecondSquared => sqrt(x * x + y * y + z * z);
}
