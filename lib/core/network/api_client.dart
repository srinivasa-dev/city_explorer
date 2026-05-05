import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';

/// Result type for API responses — wraps success data or error.
class ApiResult<T> {
  final T? data;
  final String? error;
  final int? statusCode;

  const ApiResult._({this.data, this.error, this.statusCode});

  factory ApiResult.success(T data, {int? statusCode}) =>
      ApiResult._(data: data, statusCode: statusCode);

  factory ApiResult.failure(String error, {int? statusCode}) =>
      ApiResult._(error: error, statusCode: statusCode);

  bool get isSuccess => data != null && error == null;
  bool get isFailure => error != null;
}

/// Centralized HTTP client wrapper with timeout and error handling.
class ApiClient {
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  /// Performs a GET request and returns decoded JSON.
  Future<ApiResult<dynamic>> get(String url,
      {Map<String, String>? headers}) async {
    try {
      final response = await _client
          .get(
            Uri.parse(url),
            headers: headers ?? {'Content-Type': 'application/json'},
          )
          .timeout(AppConstants.apiTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = json.decode(response.body);
        return ApiResult.success(decoded, statusCode: response.statusCode);
      } else {
        return ApiResult.failure(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
          statusCode: response.statusCode,
        );
      }
    } on Exception catch (e) {
      return ApiResult.failure('Network error: ${e.toString()}');
    }
  }

  /// Performs a POST request with JSON body.
  Future<ApiResult<dynamic>> post(
    String url, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _client
          .post(
            Uri.parse(url),
            headers: headers ??
                {
                  'Content-Type': 'application/json; charset=UTF-8',
                },
            body: body != null ? json.encode(body) : null,
          )
          .timeout(AppConstants.apiTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = json.decode(response.body);
        return ApiResult.success(decoded, statusCode: response.statusCode);
      } else {
        return ApiResult.failure(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
          statusCode: response.statusCode,
        );
      }
    } on Exception catch (e) {
      return ApiResult.failure('Network error: ${e.toString()}');
    }
  }

  /// Close the underlying client.
  void dispose() {
    _client.close();
  }
}
