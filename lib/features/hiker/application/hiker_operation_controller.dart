import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:rescate_montana/data/datasources/accelerometer_datasource.dart';
import 'package:rescate_montana/data/datasources/geolocator_datasource.dart';
import 'package:rescate_montana/data/datasources/supabase_datasource.dart';
import 'package:rescate_montana/data/models/accelerometer_reading.dart';
import 'package:rescate_montana/data/models/device_location.dart';
import 'package:rescate_montana/features/chat/application/session_chat_controller.dart';
import 'package:rescate_montana/features/hiker/domain/services/fall_detector.dart';

class HikerOperationController extends ChangeNotifier {
  HikerOperationController({
    required this.supabaseDatasource,
    GeolocatorDatasource? geolocatorDatasource,
    AccelerometerDatasource? accelerometerDatasource,
    FallDetector? fallDetector,
  }) : _geolocatorDatasource = geolocatorDatasource ?? GeolocatorDatasource(),
       _accelerometerDatasource =
           accelerometerDatasource ?? AccelerometerDatasource(),
       _fallDetector = fallDetector ?? FallDetector();

  static const _locationInterval = Duration(seconds: 15);

  final SupabaseDatasource? supabaseDatasource;
  final GeolocatorDatasource _geolocatorDatasource;
  final AccelerometerDatasource _accelerometerDatasource;
  final FallDetector _fallDetector;

  DeviceLocation? latestLocation;
  String locationStatus = 'Operación no iniciada';
  String? locationError;
  String sensorStatus = 'Sensor sin iniciar';
  String? sensorError;
  String? fallStatus;
  double? latestAcceleration;
  String? readingSource;
  double? _impactAcceleration;
  bool _impactWasSimulated = false;
  int? secondsRemaining;
  bool isStarting = false;
  bool isActive = false;

  Timer? _locationTimer;
  Timer? _fallTimer;
  Future<void>? _locationCapture;
  StreamSubscription<AccelerometerReading>? _sensorSubscription;
  SessionChatController? _chatController;
  bool _isCapturingLocation = false;
  bool _locationCapturePending = false;
  bool _permissionBlocked = false;
  bool _isForeground = true;
  bool _isClosed = false;
  int _locationGeneration = 0;

  SessionChatController? get chatController => _chatController;

  Future<void> startMonitoring() async {
    if (_isClosed || isActive || isStarting) return;
    final supabaseDatasource = this.supabaseDatasource;
    if (supabaseDatasource == null) {
      locationStatus = 'Supabase no está configurado';
      locationError =
          'Configura Supabase para guardar y compartir la ubicación.';
      notifyListeners();
      return;
    }

    isStarting = true;
    notifyListeners();
    try {
      isActive = true;
      locationStatus = 'Solicitando ubicación…';
      locationError = null;
      sensorStatus = 'Iniciando sensor…';
      _chatController = SessionChatController(
        supabaseDatasource: supabaseDatasource,
        senderRole: 'andinista',
      )..start();
      _startLocationTimer();
      _startAccelerometer();
      notifyListeners();
      await _captureLocation();
    } finally {
      isStarting = false;
      if (!_isClosed) notifyListeners();
    }
  }

  Future<void> retryLocation() async {
    if (_isClosed || !isActive || supabaseDatasource == null) return;
    _permissionBlocked = false;
    _startLocationTimer();
    await _captureLocation();
  }

  Future<void> pauseMonitoring() async {
    if (_isClosed || !isActive || !_isForeground) return;
    _isForeground = false;
    _locationGeneration++;
    _locationTimer?.cancel();
    _locationTimer = null;
    _locationCapturePending = false;
    await _locationCapture;
    try {
      await _stopAccelerometer();
    } catch (error) {
      sensorStatus = 'No se pudo pausar el acelerómetro';
      sensorError = '$error';
      notifyListeners();
    }
  }

  Future<void> resumeMonitoring() async {
    if (_isClosed || !isActive || _isForeground) return;
    _isForeground = true;
    _startLocationTimer();
    _startAccelerometer();
    await _captureLocation();
  }

  void simulateFallForTesting() {
    if (_isClosed || !isActive) return;
    final start = DateTime.now();
    _handleReading(
      AccelerometerReading(x: 0, y: 0, z: 0.5, timestamp: start),
      simulated: true,
    );
    _handleReading(
      AccelerometerReading(
        x: 0,
        y: 0,
        z: 0.5,
        timestamp: start.add(const Duration(milliseconds: 350)),
      ),
      simulated: true,
    );
    _handleReading(
      AccelerometerReading(
        x: 0,
        y: 0,
        z: 25,
        timestamp: start.add(const Duration(milliseconds: 800)),
      ),
      simulated: true,
    );
  }

  Future<void> confirmSafe() async {
    if (secondsRemaining == null) return;
    _fallTimer?.cancel();
    _fallTimer = null;
    secondsRemaining = null;
    fallStatus = 'Registrando confirmación…';
    notifyListeners();
    await _recordFall(status: 'confirmed_safe');
  }

  Future<void> close() async {
    if (_isClosed) return;
    _isClosed = true;
    isActive = false;
    _locationGeneration++;
    _locationTimer?.cancel();
    _fallTimer?.cancel();
    _locationTimer = null;
    _fallTimer = null;
    _locationCapturePending = false;

    await _locationCapture;
    await _closeResource(_cancelSensorSubscription, 'suscripción del sensor');
    await _closeResource(_accelerometerDatasource.dispose, 'acelerómetro');
    await _closeResource(_geolocatorDatasource.dispose, 'GPS');
    final chatController = _chatController;
    _chatController = null;
    if (chatController != null) {
      await _closeResource(chatController.close, 'chat');
    }
    super.dispose();
  }

  void _startLocationTimer() {
    if (_isClosed || !isActive || !_isForeground || _permissionBlocked) return;
    _locationTimer ??= Timer.periodic(_locationInterval, (_) {
      if (_isCapturingLocation) {
        _locationCapturePending = true;
      } else {
        unawaited(_captureLocation());
      }
    });
  }

  Future<void> _captureLocation() async {
    final supabaseDatasource = this.supabaseDatasource;
    if (_isCapturingLocation) {
      if (!_isClosed && isActive && _isForeground) {
        _locationCapturePending = true;
      }
      return;
    }
    if (_isClosed ||
        !isActive ||
        !_isForeground ||
        supabaseDatasource == null) {
      return;
    }

    _isCapturingLocation = true;
    final captureCompleter = Completer<void>();
    final captureFuture = captureCompleter.future;
    _locationCapture = captureFuture;
    final generation = _locationGeneration;
    locationStatus = 'Obteniendo ubicación…';
    locationError = null;
    notifyListeners();

    try {
      final location = await _geolocatorDatasource.getCurrentLocation();
      if (!_canContinueLocationWrite(generation)) return;
      latestLocation = location;
      await supabaseDatasource.saveLocation(location: location);
      if (!_canContinueLocationWrite(generation)) return;
      locationStatus = 'Ubicación compartida';
      locationError = null;
      notifyListeners();
    } on LocationAccessException catch (error) {
      if (!_canContinueLocationWrite(generation)) return;
      _permissionBlocked = true;
      _locationCapturePending = false;
      _locationTimer?.cancel();
      _locationTimer = null;
      locationStatus = 'Ubicación detenida';
      locationError = error.message;
      notifyListeners();
    } catch (error) {
      if (!_canContinueLocationWrite(generation)) return;
      locationStatus = 'No se pudo compartir la ubicación';
      locationError = '$error';
      notifyListeners();
    } finally {
      _isCapturingLocation = false;
      if (identical(_locationCapture, captureFuture)) {
        _locationCapture = null;
      }
      captureCompleter.complete();
      if (_locationCapturePending &&
          !_isClosed &&
          isActive &&
          _isForeground &&
          !_permissionBlocked) {
        _locationCapturePending = false;
        unawaited(_captureLocation());
      }
    }
  }

  bool _canContinueLocationWrite(int generation) =>
      !_isClosed &&
      isActive &&
      _isForeground &&
      generation == _locationGeneration;

  void _startAccelerometer() {
    if (_isClosed || !isActive || !_isForeground) return;
    if (_sensorSubscription != null) return;

    StreamSubscription<AccelerometerReading>? subscription;
    try {
      subscription = _accelerometerDatasource.readings.listen(
        _handleAccelerometerReading,
        onError: (Object error, StackTrace stackTrace) {
          sensorStatus = 'Error en el acelerómetro';
          sensorError = '$error';
          notifyListeners();
        },
      );
      _accelerometerDatasource.startListening();
      _sensorSubscription = subscription;
      sensorStatus = 'Acelerómetro activo';
      sensorError = null;
    } catch (error) {
      unawaited(subscription?.cancel());
      sensorStatus = 'No se pudo iniciar el acelerómetro';
      sensorError = '$error';
    }
    notifyListeners();
  }

  void _handleAccelerometerReading(AccelerometerReading reading) {
    _handleReading(reading);
  }

  void _handleReading(AccelerometerReading reading, {bool simulated = false}) {
    if (_isClosed || !isActive) return;
    latestAcceleration = reading.magnitudeMetersPerSecondSquared;
    readingSource = simulated ? 'SIMULADA' : 'REAL';
    final impact = _fallDetector.addReading(reading);
    if (impact != null) {
      _startFallCountdown(impact, simulated: simulated);
    }
    notifyListeners();
  }

  Future<void> _stopAccelerometer() async {
    await _cancelSensorSubscription();
    await _accelerometerDatasource.stopListening();
    sensorStatus = 'Acelerómetro pausado';
    notifyListeners();
  }

  Future<void> _cancelSensorSubscription() async {
    final subscription = _sensorSubscription;
    _sensorSubscription = null;
    await subscription?.cancel();
  }

  void _startFallCountdown(double impact, {required bool simulated}) {
    if (secondsRemaining != null || _isClosed) return;
    _fallDetector.reset();
    _impactAcceleration = impact;
    _impactWasSimulated = simulated;
    secondsRemaining = 20;
    fallStatus = simulated
        ? 'Posible caída simulada detectada'
        : 'Posible caída real detectada';
    _fallTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final remaining = secondsRemaining;
      if (remaining == null) {
        timer.cancel();
        return;
      }
      if (remaining <= 1) {
        timer.cancel();
        _fallTimer = null;
        secondsRemaining = null;
        fallStatus = 'Enviando alerta…';
        notifyListeners();
        unawaited(_recordFall(status: 'alert_sent'));
      } else {
        secondsRemaining = remaining - 1;
        notifyListeners();
      }
    });
    notifyListeners();
  }

  Future<void> _recordFall({required String status}) async {
    final supabaseDatasource = this.supabaseDatasource;
    if (_isClosed) return;
    if (supabaseDatasource == null) {
      fallStatus =
          'No se pudo enviar el aviso porque Supabase no está configurado.';
      notifyListeners();
      return;
    }

    final isAlert = status == 'alert_sent';
    final simulationPrefix = _impactWasSimulated ? 'SIMULACIÓN: ' : '';
    final eventDescription = isAlert
        ? '${simulationPrefix}ALERTA: posible caída. Aceleración de impacto: '
              '${_impactAcceleration?.toStringAsFixed(2) ?? 'desconocida'} m/s².'
        : '${simulationPrefix}El andinista confirmó que está bien después de '
              'una posible caída.';
    final coordinateDescription = latestLocation == null
        ? ' No se obtuvo una ubicación GPS.'
        : ' Última ubicación: ${latestLocation!.latitude}, '
              '${latestLocation!.longitude}.';
    String? eventError;
    String? messageError;

    try {
      await supabaseDatasource.recordFallEvent(
        latitude: latestLocation?.latitude,
        longitude: latestLocation?.longitude,
        acceleration: _impactAcceleration ?? 0,
        status: status,
      );
    } catch (error) {
      eventError = '$error';
    }

    try {
      await supabaseDatasource.sendMessage(
        senderRole: 'sistema',
        messageType: 'system',
        content: '$eventDescription$coordinateDescription',
      );
    } catch (error) {
      messageError = '$error';
    }

    if (_isClosed) return;
    if (eventError == null && messageError == null) {
      fallStatus = isAlert
          ? 'Alerta enviada al rescatista'
          : 'Confirmación registrada y notificada';
    } else {
      fallStatus = [
        if (eventError != null) 'Evento: $eventError',
        if (messageError != null) 'Notificación: $messageError',
      ].join('\n');
    }
    notifyListeners();
  }

  Future<void> _closeResource(
    Future<void> Function() close,
    String resourceName,
  ) async {
    try {
      await close();
    } catch (error) {
      debugPrint('No se pudo detener $resourceName: $error');
    }
  }
}
