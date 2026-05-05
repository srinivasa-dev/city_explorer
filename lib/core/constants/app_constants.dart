/// App-wide constants used across all features.
class AppConstants {
  AppConstants._();

  // ── App Info ──
  static const String appName = 'City Explorer';
  static const String appVersion = '1.0.0';
  static const String appDescription =
      'Discover cities, people, and places around the world.';

  // ── API Base URLs ──
  static const String jsonPlaceholderBaseUrl =
      'https://jsonplaceholder.typicode.com';
  static const String openMeteoBaseUrl =
      'https://api.open-meteo.com/v1/forecast';
  static const String openMeteoGeocodingUrl =
      'https://geocoding-api.open-meteo.com/v1/search';

  // ── SharedPreferences Keys ──
  static const String themeKey = 'app_theme_mode';
  static const String cachedUsersKey = 'cached_users';
  static const String cachedPostsKey = 'cached_posts';
  static const String cachedWeatherKey = 'cached_weather';

  // ── Pagination ──
  static const int postsPageSize = 10;

  // ── Timeouts ──
  static const Duration apiTimeout = Duration(seconds: 15);

  // ── Asset Paths ──
  static const String logoPath = 'assets/images/logo.png';
  static const String emptyStatePath = 'assets/images/empty_state.png';
  static const String placeholderUserPath =
      'assets/images/placeholder_user.png';
}
