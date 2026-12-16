import 'dart:async';

import 'package:rescate_montana/data/models/accelerometer_reading.dart';
import 'package:sensors_plus/sensors_plus.dart';

typedef AccelerometerEventStreamFactory = Stream<AccelerometerEvent> Function(
  Duration samplingPeriod,
);

class AccelerometerDatasource {
  AccelerometerDatasource({
    this.samplingPeriod = SensorInterval.normalInterval,
    AccelerometerEventStreamFactory? eventStreamFactory,
  }) : _eventStreamFactory = eventStreamFactory ?? _accelerometerEventStream;

  final Duration samplingPeriod;
  final AccelerometerEventStreamFactory _eventStreamFactory;
  final StreamController<AccelerometerReading> _readings =
      StreamController<AccelerometerReading>.broadcast();

  StreamSubscription<AccelerometerEvent>? _subscription;
  bool _isDisposed = false;

  Stream<AccelerometerReading> get readings => _readings.stream;

  void startListening() {
    _ensureNotDisposed();
    if (_subscription != null) return;

    final eventStream = _eventStreamFactory(samplingPeriod);
    late final StreamSubscription<AccelerometerEvent> subscription;
    var completed = false;
    subscription = eventStream.listen(
      (event) => _readings.add(
        AccelerometerReading(
          x: event.x,
          y: event.y,
          z: event.z,
          timestamp: event.timestamp,
        ),
      ),
      onError: (Object error, StackTrace stackTrace) {
        _readings.addError(error, stackTrace);
      },
      onDone: () {
        completed = true;
        if (identical(_subscription, subscription)) {
          _subscription = null;
        }
      },
    );
    if (!completed) _subscription = subscription;
  }

  Future<void> stopListening() async {
    final subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
  }

  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    await stopListening();
    await _readings.close();
  }

  void _ensureNotDisposed() {
    if (_isDisposed) {
      throw StateError('AccelerometerDatasource has been disposed.');
    }
  }

  static Stream<AccelerometerEvent> _accelerometerEventStream(
    Duration samplingPeriod,
  ) {
    return accelerometerEventStream(samplingPeriod: samplingPeriod);
  }
}
