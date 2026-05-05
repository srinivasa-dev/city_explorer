import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../model/user_model.dart';

/// Repository for user data — fetches from API with local caching.
class UserRepository {
  final ApiClient _apiClient;

  UserRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  /// Fetches all users from JSONPlaceholder.
  /// Uses cached data as fallback when API fails.
  Future<List<User>> getUsers({bool forceRefresh = false}) async {
    // Try cache first if not forcing refresh
    if (!forceRefresh) {
      final cached = await _getCachedUsers();
      if (cached != null && cached.isNotEmpty) {
        // Return cached data, but also trigger a background refresh
        _refreshCache();
        return cached;
      }
    }

    final result = await _apiClient.get(
      '${AppConstants.jsonPlaceholderBaseUrl}/users',
    );

    if (result.isSuccess) {
      final users = (result.data as List)
          .map((json) => User.fromJson(json as Map<String, dynamic>))
          .toList();

      // Cache the response
      await _cacheUsers(users);
      return users;
    }

    // Fallback to cache on error
    final cached = await _getCachedUsers();
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    throw Exception(result.error ?? 'Failed to fetch users');
  }

  /// Fetches a single user by ID.
  Future<User> getUserById(int id) async {
    final result = await _apiClient.get(
      '${AppConstants.jsonPlaceholderBaseUrl}/users/$id',
    );

    if (result.isSuccess) {
      return User.fromJson(result.data as Map<String, dynamic>);
    }

    throw Exception(result.error ?? 'Failed to fetch user');
  }

  // ── Caching ──

  Future<void> _cacheUsers(List<User> users) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = users.map((u) => u.toJson()).toList();
      await prefs.setString(AppConstants.cachedUsersKey, json.encode(jsonList));
    } catch (_) {
      // Silently fail caching
    }
  }

  Future<List<User>?> _getCachedUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(AppConstants.cachedUsersKey);
      if (cached == null) return null;
      final jsonList = json.decode(cached) as List;
      return jsonList
          .map((j) => User.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> _refreshCache() async {
    try {
      final result = await _apiClient.get(
        '${AppConstants.jsonPlaceholderBaseUrl}/users',
      );
      if (result.isSuccess) {
        final users = (result.data as List)
            .map((json) => User.fromJson(json as Map<String, dynamic>))
            .toList();
        await _cacheUsers(users);
      }
    } catch (_) {
      // Background refresh failed silently
    }
  }
}
