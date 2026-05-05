import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'features/home/view/home_screen.dart';
import 'features/users/view/user_list_screen.dart';
import 'features/posts/view/post_list_screen.dart';
import 'features/weather/view/weather_screen.dart';
import 'features/converter/view/converter_screen.dart';
import 'features/permissions/view/permissions_screen.dart';
import 'features/settings/view/settings_screen.dart';
import 'features/settings/bloc/theme_cubit.dart';

/// Root widget — provides BLoC/Cubit providers and configures theming.
class CityExplorerApp extends StatelessWidget {
  const CityExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ThemeCubit(),
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeState.themeMode,
            home: const _MainShell(),
          );
        },
      ),
    );
  }
}

/// Main shell with bottom navigation bar.
class _MainShell extends StatefulWidget {
  const _MainShell();

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(onNavigate: (index) => setState(() => _currentIndex = index)),
          const UserListScreen(),
          const PostListScreen(),
          const WeatherScreen(),
          const _MoreScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'People',
          ),
          NavigationDestination(
            icon: Icon(Icons.article_outlined),
            selectedIcon: Icon(Icons.article),
            label: 'Posts',
          ),
          NavigationDestination(
            icon: Icon(Icons.cloud_outlined),
            selectedIcon: Icon(Icons.cloud),
            label: 'Weather',
          ),
          NavigationDestination(
            icon: Icon(Icons.more_horiz),
            selectedIcon: Icon(Icons.more_horiz),
            label: 'More',
          ),
        ],
      ),
    );
  }
}

/// "More" screen — gateway to Converter, Permissions, Settings.
class _MoreScreen extends StatelessWidget {
  const _MoreScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _MoreTile(
            icon: Icons.swap_horiz,
            title: AppStrings.converterTitle,
            subtitle: 'Temperature, length, weight',
            color: const Color(0xFFFFA726),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ConverterScreen())),
          ),
          const SizedBox(height: 8),
          _MoreTile(
            icon: Icons.security,
            title: AppStrings.permissionsTitle,
            subtitle: 'Camera, location, photos, files',
            color: const Color(0xFF7B1FA2),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PermissionsScreen())),
          ),
          const SizedBox(height: 8),
          _MoreTile(
            icon: Icons.settings,
            title: AppStrings.settingsTitle,
            subtitle: 'Theme, about, device info',
            color: const Color(0xFF546E7A),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _MoreTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48, height: 48,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: theme.textTheme.titleMedium),
        subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
        trailing: Icon(Icons.chevron_right, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
