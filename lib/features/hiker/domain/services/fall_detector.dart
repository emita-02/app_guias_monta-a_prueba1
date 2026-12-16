import 'package:rescate_montana/data/models/accelerometer_reading.dart';

class FallDetector {
  FallDetector({
    this.freeFallThreshold = 2,
    this.impactThreshold = 20,
    this.minimumFreeFallDuration = const Duration(milliseconds: 300),
    this.impactWindow = const Duration(seconds: 2),
  });

  final double freeFallThreshold;
  final double impactThreshold;
  final Duration minimumFreeFallDuration;
  final Duration impactWindow;

  DateTime? _freeFallStartedAt;
  bool _freeFallConfirmed = false;

  double? addReading(AccelerometerReading reading) {
    final magnitude = reading.magnitudeMetersPerSecondSquared;
    final startedAt = _freeFallStartedAt;

    if (startedAt == null) {
      if (magnitude < freeFallThreshold) {
        _freeFallStartedAt = reading.timestamp;
      }
      return null;
    }

    final elapsed = reading.timestamp.difference(startedAt);
    if (elapsed.isNegative || elapsed > impactWindow) {
      _resetFor(reading, magnitude);
      return null;
    }

    if (!_freeFallConfirmed) {
      if (magnitude >= freeFallThreshold) {
        reset();
        return null;
      }
      if (elapsed >= minimumFreeFallDuration) {
        _freeFallConfirmed = true;
      }
      return null;
    }

    if (magnitude >= impactThreshold) {
      reset();
      return magnitude;
    }

    return null;
  }

  void reset() {
    _freeFallStartedAt = null;
    _freeFallConfirmed = false;
  }

  void _resetFor(AccelerometerReading reading, double magnitude) {
    _freeFallStartedAt = magnitude < freeFallThreshold
        ? reading.timestamp
        : null;
    _freeFallConfirmed = false;
  }
}
