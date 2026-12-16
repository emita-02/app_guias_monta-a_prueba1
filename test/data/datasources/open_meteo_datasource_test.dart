import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rescate_montana/data/datasources/open_meteo_datasource.dart';

void main() {
  const latitude = -0.1807;
  const longitude = -78.4678;

  test('requests Quito weather and parses current temperature and wind', () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'api.open-meteo.com');
      expect(request.url.path, '/v1/forecast');
      expect(request.url.queryParameters, {
        'latitude': '$latitude',
        'longitude': '$longitude',
        'current': 'temperature_2m,wind_speed_10m',
        'wind_speed_unit': 'ms',
        'timezone': 'auto',
      });

      return http.Response(
        jsonEncode({
          'current': {
            'temperature_2m': 18.5,
            'wind_speed_10m': 2.4,
          },
        }),
        200,
      );
    });
    addTearDown(client.close);

    final weather = await OpenMeteoDatasource(client).getCurrentWeather(
      latitude: latitude,
      longitude: longitude,
    );

    expect(weather.temperatureCelsius, 18.5);
    expect(weather.windSpeedMetersPerSecond, 2.4);
  });

  test('reports non-success HTTP responses', () async {
    final client = MockClient(
      (_) async => http.Response('Unavailable', 503),
    );
    addTearDown(client.close);

    await expectLater(
      OpenMeteoDatasource(client).getCurrentWeather(
        latitude: latitude,
        longitude: longitude,
      ),
      throwsA(
        isA<OpenMeteoHttpException>().having(
          (error) => error.statusCode,
          'statusCode',
          503,
        ),
      ),
    );
  });

  test('reports invalid weather responses', () async {
    final client = MockClient((_) async => http.Response('{}', 200));
    addTearDown(client.close);

    await expectLater(
      OpenMeteoDatasource(client).getCurrentWeather(
        latitude: latitude,
        longitude: longitude,
      ),
      throwsA(isA<OpenMeteoResponseException>()),
    );
  });

  test('reports connection failures', () async {
    final client = MockClient(
      (request) async => throw http.ClientException('offline', request.url),
    );
    addTearDown(client.close);

    await expectLater(
      OpenMeteoDatasource(client).getCurrentWeather(
        latitude: latitude,
        longitude: longitude,
      ),
      throwsA(isA<OpenMeteoConnectionException>()),
    );
  });
}
