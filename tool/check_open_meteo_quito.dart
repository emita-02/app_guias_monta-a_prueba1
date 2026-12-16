import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:rescate_montana/data/datasources/open_meteo_datasource.dart';

Future<void> main() async {
  final client = http.Client();

  try {
    final weather = await OpenMeteoDatasource(client)
        .getCurrentWeather(latitude: -0.1807, longitude: -78.4678);

    stdout.writeln('Quito (-0.1807, -78.4678)');
    stdout.writeln('Temperatura actual: ${weather.temperatureCelsius} °C');
    stdout.writeln(
      'Velocidad del viento: ${weather.windSpeedMetersPerSecond} m/s',
    );
  } on OpenMeteoException catch (error) {
    stderr.writeln('No se pudo consultar Open-Meteo: $error');
    exitCode = 1;
  } finally {
    client.close();
  }
}
