  class CurrentWeather {
  const CurrentWeather({
    required this.temperatureCelsius,
    required this.windSpeedMetersPerSecond,
  });

  final double temperatureCelsius;
  final double windSpeedMetersPerSecond;

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    if (current is! Map<String, dynamic>) {
      throw const FormatException('Missing current weather data.');
    }

    final temperature = current['temperature_2m'];
    final windSpeed = current['wind_speed_10m'];
    if (temperature is! num ||
        !temperature.isFinite ||
        windSpeed is! num ||
        !windSpeed.isFinite) {
      throw const FormatException('Invalid current weather values.');
    }

    return CurrentWeather(
      temperatureCelsius: temperature.toDouble(),
      windSpeedMetersPerSecond: windSpeed.toDouble(),
    );
  }
}
