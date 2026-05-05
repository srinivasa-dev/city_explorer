import 'package:flutter/material.dart';

/// Named route constants and route generation.
class AppRouter {
  AppRouter._();

  // ── Route Names ──
  static const String home = '/';
  static const String userDetail = '/user-detail';
  static const String postDetail = '/post-detail';
  static const String createPost = '/create-post';
  static const String weatherSearch = '/weather';
  static const String converter = '/converter';
  static const String permissions = '/permissions';
  static const String settings = '/settings';

  /// Generates routes from route name and arguments.
  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    // Route generation is handled by the main app's onGenerateRoute.
    // This class only provides route name constants.
    return MaterialPageRoute(
      builder: (_) => const Scaffold(
        body: Center(child: Text('Route not found')),
      ),
    );
  }
}
