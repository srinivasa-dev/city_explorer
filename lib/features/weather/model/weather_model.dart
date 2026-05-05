import 'package:equatable/equatable.dart';

/// Weather data from Open-Meteo API.
class WeatherData extends Equatable {
  final double latitude;
  final double longitude;
  final String timezone;
  final CurrentWeather current;
  final List<HourlyWeather> hourly;

  const WeatherData({
    required this.latitude,
    required this.longitude,
    required this.timezone,
    required this.current,
    required this.hourly,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final currentJson = json['current'] as Map<String, dynamic>? ?? {};
    final hourlyJson = json['hourly'] as Map<String, dynamic>? ?? {};

    // Parse hourly data into list of HourlyWeather
    final times = (hourlyJson['time'] as List?)?.cast<String>() ?? [];
    final temps =
        (hourlyJson['temperature_2m'] as List?)?.cast<num>() ?? [];
    final humidities =
        (hourlyJson['relative_humidity_2m'] as List?)?.cast<num>() ?? [];
    final windSpeeds =
        (hourlyJson['wind_speed_10m'] as List?)?.cast<num>() ?? [];
    final weatherCodes =
        (hourlyJson['weather_code'] as List?)?.cast<num>() ?? [];

    final hourlyList = <HourlyWeather>[];
    for (int i = 0; i < times.length && i < 24; i++) {
      hourlyList.add(HourlyWeather(
        time: times[i],
        temperature: i < temps.length ? temps[i].toDouble() : 0,
        humidity: i < humidities.length ? humidities[i].toInt() : 0,
        windSpeed: i < windSpeeds.length ? windSpeeds[i].toDouble() : 0,
        weatherCode: i < weatherCodes.length ? weatherCodes[i].toInt() : 0,
      ));
    }

    return WeatherData(
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      timezone: json['timezone'] as String? ?? '',
      current: CurrentWeather.fromJson(currentJson),
      hourly: hourlyList,
    );
  }

  /// Compute daily min/max/avg temperature from hourly data.
  double get dailyMinTemp {
    if (hourly.isEmpty) return 0;
    return hourly.map((h) => h.temperature).reduce((a, b) => a < b ? a : b);
  }

  double get dailyMaxTemp {
    if (hourly.isEmpty) return 0;
    return hourly.map((h) => h.temperature).reduce((a, b) => a > b ? a : b);
  }

  double get dailyAvgTemp {
    if (hourly.isEmpty) return 0;
    final sum = hourly.fold<double>(0, (acc, h) => acc + h.temperature);
    return sum / hourly.length;
  }

  @override
  List<Object> get props => [latitude, longitude, timezone, current, hourly];
}

class CurrentWeather extends Equatable {
  final double temperature;
  final double windSpeed;
  final int windDirection;
  final int weatherCode;
  final int humidity;

  const CurrentWeather({
    required this.temperature,
    required this.windSpeed,
    required this.windDirection,
    required this.weatherCode,
    required this.humidity,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      temperature: (json['temperature_2m'] as num?)?.toDouble() ?? 0,
      windSpeed: (json['wind_speed_10m'] as num?)?.toDouble() ?? 0,
      windDirection: (json['wind_direction_10m'] as num?)?.toInt() ?? 0,
      weatherCode: (json['weather_code'] as num?)?.toInt() ?? 0,
      humidity: (json['relative_humidity_2m'] as num?)?.toInt() ?? 0,
    );
  }

  /// Maps WMO weather codes to human-readable descriptions.
  String get description {
    switch (weatherCode) {
      case 0:
        return 'Clear sky';
      case 1:
        return 'Mainly clear';
      case 2:
        return 'Partly cloudy';
      case 3:
        return 'Overcast';
      case 45:
      case 48:
        return 'Foggy';
      case 51:
      case 53:
      case 55:
        return 'Drizzle';
      case 61:
      case 63:
      case 65:
        return 'Rain';
      case 66:
      case 67:
        return 'Freezing rain';
      case 71:
      case 73:
      case 75:
        return 'Snowfall';
      case 77:
        return 'Snow grains';
      case 80:
      case 81:
      case 82:
        return 'Rain showers';
      case 85:
      case 86:
        return 'Snow showers';
      case 95:
        return 'Thunderstorm';
      case 96:
      case 99:
        return 'Thunderstorm with hail';
      default:
        return 'Unknown';
    }
  }

  /// Maps WMO weather codes to emoji icons.
  String get icon {
    switch (weatherCode) {
      case 0:
        return '☀️';
      case 1:
        return '🌤️';
      case 2:
        return '⛅';
      case 3:
        return '☁️';
      case 45:
      case 48:
        return '🌫️';
      case 51:
      case 53:
      case 55:
        return '🌦️';
      case 61:
      case 63:
      case 65:
        return '🌧️';
      case 66:
      case 67:
        return '🌨️';
      case 71:
      case 73:
      case 75:
      case 77:
        return '❄️';
      case 80:
      case 81:
      case 82:
        return '🌧️';
      case 85:
      case 86:
        return '🌨️';
      case 95:
      case 96:
      case 99:
        return '⛈️';
      default:
        return '🌡️';
    }
  }

  @override
  List<Object> get props =>
      [temperature, windSpeed, windDirection, weatherCode, humidity];
}

class HourlyWeather extends Equatable {
  final String time;
  final double temperature;
  final int humidity;
  final double windSpeed;
  final int weatherCode;

  const HourlyWeather({
    required this.time,
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.weatherCode,
  });

  /// Extract the hour portion from ISO time string (e.g., "2024-01-15T14:00" → "14:00").
  String get hourLabel {
    final parts = time.split('T');
    return parts.length > 1 ? parts[1] : time;
  }

  @override
  List<Object> get props => [time, temperature, humidity, windSpeed, weatherCode];
}

/// City result from Open-Meteo geocoding API.
class GeoCity extends Equatable {
  final String name;
  final String country;
  final double latitude;
  final double longitude;
  final String? admin1; // State/Province

  const GeoCity({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    this.admin1,
  });

  factory GeoCity.fromJson(Map<String, dynamic> json) {
    return GeoCity(
      name: json['name'] as String? ?? '',
      country: json['country'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      admin1: json['admin1'] as String?,
    );
  }

  String get displayName {
    final parts = [name];
    if (admin1 != null && admin1!.isNotEmpty) parts.add(admin1!);
    parts.add(country);
    return parts.join(', ');
  }

  @override
  List<Object?> get props => [name, country, latitude, longitude, admin1];
}
