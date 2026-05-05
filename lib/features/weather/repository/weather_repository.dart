import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../model/weather_model.dart';

/// Repository for weather data — uses Open-Meteo (no API key needed).
class WeatherRepository {
  final ApiClient _apiClient;

  WeatherRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  /// Search for cities by name using Open-Meteo geocoding.
  Future<List<GeoCity>> searchCities(String query) async {
    if (query.trim().length < 2) return [];

    final result = await _apiClient.get(
      '${AppConstants.openMeteoGeocodingUrl}?name=${Uri.encodeComponent(query)}&count=5&language=en&format=json',
    );

    if (result.isSuccess) {
      final results = result.data['results'] as List?;
      if (results == null) return [];
      return results
          .map((json) => GeoCity.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    throw Exception(result.error ?? 'Failed to search cities');
  }

  /// Fetches weather data for given coordinates.
  Future<WeatherData> getWeather({
    required double latitude,
    required double longitude,
  }) async {
    final url = '${AppConstants.openMeteoBaseUrl}'
        '?latitude=$latitude'
        '&longitude=$longitude'
        '&current=temperature_2m,relative_humidity_2m,wind_speed_10m,wind_direction_10m,weather_code'
        '&hourly=temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code'
        '&forecast_days=1'
        '&timezone=auto';

    final result = await _apiClient.get(url);

    if (result.isSuccess) {
      return WeatherData.fromJson(result.data as Map<String, dynamic>);
    }

    throw Exception(result.error ?? 'Failed to fetch weather');
  }
}
