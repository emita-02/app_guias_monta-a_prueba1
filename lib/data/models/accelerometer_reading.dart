import 'dart:math';

class AccelerometerReading {
  const AccelerometerReading({
    required this.x,
    required this.y,
    required this.z,
  });

  final double x;
  final double y;
  final double z;

  double get magnitudeMetersPerSecondSquared => sqrt(x * x + y * y + z * z);
}
