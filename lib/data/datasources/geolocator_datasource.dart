import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:rescate_montana/data/models/device_location.dart';

class GeolocatorDatasource {
  GeolocatorDatasource({GeolocatorPlatform? geolocatorPlatform})
    : _geolocator = geolocatorPlatform ?? GeolocatorPlatform.instance;

  static const _currentPositionSettings = LocationSettings(
    accuracy: LocationAccuracy.high,
    timeLimit: Duration(seconds: 15),
  );
  static const _streamPositionSettings = LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 5,
  );

  final GeolocatorPlatform _geolocator;
  final StreamController<DeviceLocation> _locationUpdates =
      StreamController<DeviceLocation>.broadcast();

  StreamSubscription<Position>? _positionSubscription;
  bool _isDisposed = false;

  Stream<DeviceLocation> get locationUpdates => _locationUpdates.stream;

  Future<DeviceLocation> getCurrentLocation() async {
    _ensureNotDisposed();
    await _ensureLocationPermission();

    try {
      final position = await _geolocator.getCurrentPosition(
        locationSettings: _currentPositionSettings,
      );
      return _toDeviceLocation(position);
    } on LocationServiceDisabledException {
      throw const LocationServicesDisabledException();
    } on PermissionDeniedException {
      throw const LocationPermissionDeniedException();
    }
  }

  Future<void> startLocationUpdates() async {
    _ensureNotDisposed();
    if (_positionSubscription != null) return;

    await _ensureLocationPermission();
    if (_positionSubscription != null) return;

    _positionSubscription = _geolocator
        .getPositionStream(locationSettings: _streamPositionSettings)
        .listen(
          (position) => _locationUpdates.add(_toDeviceLocation(position)),
          onError: (Object error, StackTrace stackTrace) {
            _locationUpdates.addError(error, stackTrace);
          },
        );
  }

  Future<void> stopLocationUpdates() async {
    final subscription = _positionSubscription;
    _positionSubscription = null;
    await subscription?.cancel();
  }

  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    await stopLocationUpdates();
    await _locationUpdates.close();
  }

  Future<void> _ensureLocationPermission() async {
    if (!await _geolocator.isLocationServiceEnabled()) {
      throw const LocationServicesDisabledException();
    }

    var permission = await _geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationPermissionDeniedForeverException();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationPermissionDeniedException();
    }
  }

  void _ensureNotDisposed() {
    if (_isDisposed) {
      throw StateError('GeolocatorDatasource has been disposed.');
    }
  }

  DeviceLocation _toDeviceLocation(Position position) {
    return DeviceLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracyMeters: position.accuracy,
    );
  }
}

sealed class LocationAccessException implements Exception {
  const LocationAccessException(this.message);

  final String message;

  @override
  String toString() => message;
}

final class LocationServicesDisabledException extends LocationAccessException {
  const LocationServicesDisabledException()
    : super(
        'Activa los servicios de ubicación para compartir tu posición con el '
        'rescatista cada 15 segundos.',
      );
}

final class LocationPermissionDeniedException extends LocationAccessException {
  const LocationPermissionDeniedException()
    : super(
        'Se necesita permiso de ubicación para compartir tu posición con el '
        'rescatista cada 15 segundos. Puedes volver a intentarlo.',
      );
}

final class LocationPermissionDeniedForeverException
    extends LocationAccessException {
  const LocationPermissionDeniedForeverException()
    : super(
        'Se necesita permiso de ubicación para compartir tu posición con el '
        'rescatista cada 15 segundos. Habilítalo en los ajustes de la '
        'aplicación y vuelve a intentarlo.',
      );
}
