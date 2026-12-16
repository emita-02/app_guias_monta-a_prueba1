import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:rescate_montana/data/datasources/open_meteo_datasource.dart';
import 'package:rescate_montana/data/datasources/supabase_datasource.dart';
import 'package:rescate_montana/data/models/current_weather.dart';
import 'package:rescate_montana/data/models/device_location.dart';
import 'package:rescate_montana/data/models/fall_event.dart';
import 'package:rescate_montana/features/chat/application/session_chat_controller.dart';

class RescuerDashboardController extends ChangeNotifier {
  RescuerDashboardController({
    required this.supabaseDatasource,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client(),
       _ownsHttpClient = httpClient == null {
    _weatherDatasource = OpenMeteoDatasource(_httpClient);
  }

  final SupabaseDatasource? supabaseDatasource;
  final http.Client _httpClient;
  final bool _ownsHttpClient;
  late final OpenMeteoDatasource _weatherDatasource;

  DeviceLocation? latestLocation;
  CurrentWeather? weather;
  List<FallEvent> fallEvents = const [];
  String? error;
  String? weatherError;
  bool isWeatherLoading = false;
  bool _isClosed = false;
  bool _hasStarted = false;
  bool _initialWeatherLoaded = false;
  int _weatherRequestId = 0;

  StreamSubscription<List<DeviceLocation>>? _locationSubscription;
  StreamSubscription<List<FallEvent>>? _fallSubscription;
  SessionChatController? _chatController;

  SessionChatController? get chatController => _chatController;

  Future<void> start() async {
    if (_isClosed || _hasStarted) return;
    _hasStarted = true;
    final supabaseDatasource = this.supabaseDatasource;
    if (supabaseDatasource == null) {
      error = 'Supabase no está configurado.';
      notifyListeners();
      return;
    }

    try {
      _chatController = SessionChatController(
        supabaseDatasource: supabaseDatasource,
        senderRole: 'rescatista',
      )..start();

      _locationSubscription = supabaseDatasource.watchLocations().listen(
        _onLocationsChanged,
        onError: (Object error, StackTrace stackTrace) {
          _setError('No se pudo recibir la ubicación: $error');
        },
      );
      _fallSubscription = supabaseDatasource.watchFallEvents().listen(
        (events) {
          if (_isClosed) return;
          fallEvents = events;
          notifyListeners();
        },
        onError: (Object error, StackTrace stackTrace) {
          _setError('No se pudieron recibir alertas: $error');
        },
      );
    } catch (subscriptionError) {
      await _stopSessionSubscriptions();
      if (!_isClosed) {
        latestLocation = null;
        _setError('No se pudo iniciar Realtime: $subscriptionError');
      }
    }
  }

  Future<void> refreshWeather() async {
    if (_isClosed) return;
    final location = latestLocation;
    if (location == null) {
      weather = null;
      weatherError = 'No se pudo obtener el clima';
      notifyListeners();
      return;
    }
    await _loadWeather(location);
  }

  Future<void> close() async {
    if (_isClosed) return;
    _isClosed = true;
    _weatherRequestId++;
    await _stopSessionSubscriptions();
    if (_ownsHttpClient) _httpClient.close();
    super.dispose();
  }

  void _onLocationsChanged(List<DeviceLocation> locations) {
    if (_isClosed) return;
    latestLocation = locations.isEmpty ? null : locations.last;
    notifyListeners();

    final location = latestLocation;
    if (location != null && !_initialWeatherLoaded) {
      _initialWeatherLoaded = true;
      unawaited(_loadWeather(location));
    }
  }

  Future<void> _loadWeather(DeviceLocation location) async {
    final requestId = ++_weatherRequestId;
    isWeatherLoading = true;
    weather = null;
    weatherError = null;
    notifyListeners();

    try {
      final result = await _weatherDatasource.getCurrentWeather(
        latitude: location.latitude,
        longitude: location.longitude,
      );
      if (_isClosed || requestId != _weatherRequestId) return;
      weather = result;
      weatherError = null;
    } catch (error, stackTrace) {
      if (_isClosed || requestId != _weatherRequestId) return;
      debugPrint('No se pudo obtener el clima: $error');
      debugPrintStack(stackTrace: stackTrace);
      weatherError = 'No se pudo obtener el clima';
    } finally {
      if (!_isClosed && requestId == _weatherRequestId) {
        isWeatherLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> _stopSessionSubscriptions() async {
    final locationSubscription = _locationSubscription;
    final fallSubscription = _fallSubscription;
    final chatController = _chatController;
    _locationSubscription = null;
    _fallSubscription = null;
    _chatController = null;

    try {
      await locationSubscription?.cancel();
    } catch (error) {
      debugPrint('No se pudo cancelar la suscripción de ubicación: $error');
    }
    try {
      await fallSubscription?.cancel();
    } catch (error) {
      debugPrint('No se pudo cancelar la suscripción de alertas: $error');
    }
    if (chatController != null) {
      try {
        await chatController.close();
      } catch (error) {
        debugPrint('No se pudo detener el chat: $error');
      }
    }
  }

  void _setError(String message) {
    if (_isClosed) return;
    error = message;
    notifyListeners();
  }
}
