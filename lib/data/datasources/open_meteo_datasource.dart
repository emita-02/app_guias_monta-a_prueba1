import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:rescate_montana/data/models/current_weather.dart';

class OpenMeteoDatasource {
  OpenMeteoDatasource(this._client);

  static final Uri _endpoint = Uri.https(
    'api.open-meteo.com',
    '/v1/forecast',
  );

  final http.Client _client;

  Future<CurrentWeather> getCurrentWeather({
    required double latitude,
    required double longitude,
  }) async {
    if (!latitude.isFinite || latitude < -90 || latitude > 90) {
      throw ArgumentError.value(latitude, 'latitude');
    }
    if (!longitude.isFinite || longitude < -180 || longitude > 180) {
      throw ArgumentError.value(longitude, 'longitude');
    }

    final uri = _endpoint.replace(
      queryParameters: {
        'latitude': '$latitude',
        'longitude': '$longitude',
        'current': 'temperature_2m,wind_speed_10m',
        'wind_speed_unit': 'ms',
        'timezone': 'auto',
      },
    );

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 10));
    } on http.ClientException catch (error) {
      throw OpenMeteoConnectionException(
        'Could not connect to Open-Meteo: $error',
      );
    } on TimeoutException {
      throw const OpenMeteoConnectionException(
        'The request to Open-Meteo timed out.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw OpenMeteoHttpException(response.statusCode);
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException catch (error) {
      throw OpenMeteoResponseException(
        'Open-Meteo returned invalid JSON: ${error.message}',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const OpenMeteoResponseException(
        'Open-Meteo returned an unexpected response.',
      );
    }

    try {
      return CurrentWeather.fromJson(decoded);
    } on FormatException catch (error) {
      throw OpenMeteoResponseException(
        'Open-Meteo returned invalid weather data: ${error.message}',
      );
    }
  }
}

sealed class OpenMeteoException implements Exception {
  const OpenMeteoException(this.message);

  final String message;

  @override
  String toString() => message;
}

final class OpenMeteoConnectionException extends OpenMeteoException {
  const OpenMeteoConnectionException(super.message);
}

final class OpenMeteoHttpException extends OpenMeteoException {
  const OpenMeteoHttpException(this.statusCode)
    : super('Open-Meteo returned HTTP $statusCode.');

  final int statusCode;
}

final class OpenMeteoResponseException extends OpenMeteoException {
  const OpenMeteoResponseException(super.message);
}
