import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../bloc/theme_cubit.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen> {
  String _batteryLevel = 'Loading...';
  bool _isFlashlightOn = false;
  late Stream<String> _batteryStream;

  static const _hardwareChannel = MethodChannel('com.example.city_explorer/hardware');
  static const _batteryStateChannel = EventChannel('com.example.city_explorer/battery_state');

  @override
  void initState() {
    super.initState();
    _fetchBatteryLevel();
    _batteryStream = _batteryStateChannel.receiveBroadcastStream().map((event) => event.toString());
  }

  Future<void> _fetchBatteryLevel() async {
    try {
      final int result = await _hardwareChannel.invokeMethod('getBatteryLevel');
      if (mounted) setState(() => _batteryLevel = '$result%');
    } on PlatformException catch (_) {
      if (mounted) setState(() => _batteryLevel = 'Not available');
    } on MissingPluginException catch (_) {
      if (mounted) setState(() => _batteryLevel = 'Channel not found');
    }
  }

  Future<void> _toggleFlashlight(bool value) async {
    try {
      await _hardwareChannel.invokeMethod('toggleFlashlight', {'on': value});
      if (mounted) setState(() => _isFlashlightOn = value);
    } on PlatformException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Flashlight error: ${e.message}')));
    } on MissingPluginException catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Flashlight channel not found')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settingsTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // ── Theme Section ──
          Text(AppStrings.settingsTheme, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 16),
          BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, state) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(children: [
                    _ThemeOption(
                      icon: Icons.brightness_auto,
                      title: AppStrings.settingsSystemMode,
                      isSelected: state.themeMode == ThemeMode.system,
                      onTap: () => context.read<ThemeCubit>().setTheme(ThemeMode.system),
                    ),
                    const Divider(height: 1),
                    _ThemeOption(
                      icon: Icons.light_mode,
                      title: AppStrings.settingsLightMode,
                      isSelected: state.themeMode == ThemeMode.light,
                      onTap: () => context.read<ThemeCubit>().setTheme(ThemeMode.light),
                    ),
                    const Divider(height: 1),
                    _ThemeOption(
                      icon: Icons.dark_mode,
                      title: AppStrings.settingsDarkMode,
                      isSelected: state.themeMode == ThemeMode.dark,
                      onTap: () => context.read<ThemeCubit>().setTheme(ThemeMode.dark),
                    ),
                  ]),
                ),
              );
            },
          ),
          const SizedBox(height: 32),

          // ── Hardware Control Section ──
          Text('Hardware Control', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                // Flashlight Toggle (MethodChannel)
                Row(children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(color: AppColors.warning.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.highlight, color: AppColors.warning),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Flashlight', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text('MethodChannel Control', style: theme.textTheme.bodySmall),
                  ])),
                  Switch(value: _isFlashlightOn, onChanged: _toggleFlashlight),
                ]),
                const Divider(height: 32),
                
                // Battery Level (MethodChannel)
                Row(children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.battery_charging_full, color: AppColors.success),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Battery Level', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text('MethodChannel Sync', style: theme.textTheme.bodySmall),
                  ])),
                  Text(_batteryLevel, style: theme.textTheme.titleLarge?.copyWith(color: AppColors.success)),
                  IconButton(icon: const Icon(Icons.refresh, size: 20), onPressed: _fetchBatteryLevel),
                ]),
                const Divider(height: 32),

                // Battery State (EventChannel)
                Row(children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(color: AppColors.info.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.stream, color: AppColors.info),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Battery Status', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text('EventChannel Stream', style: theme.textTheme.bodySmall),
                  ])),
                  StreamBuilder<String>(
                    stream: _batteryStream,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) return Text('Error', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error));
                      if (snapshot.connectionState == ConnectionState.waiting) return const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2));
                      return Text(snapshot.data ?? 'Unknown', style: theme.textTheme.titleSmall?.copyWith(color: AppColors.info));
                    },
                  ),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 32),

          // ── About Section ──
          Text(AppStrings.settingsAbout, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                Image.asset(AppConstants.logoPath, width: 64, height: 64),
                const SizedBox(height: 12),
                Text(AppConstants.appName, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text('${AppStrings.settingsVersion} ${AppConstants.appVersion}', style: theme.textTheme.bodySmall),
                const SizedBox(height: 12),
                Text(
                  AppConstants.appDescription,
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                // Feature badges
                Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
                  _Badge(label: 'BLoC', color: AppColors.lightPrimary),
                  _Badge(label: 'MVVM', color: AppColors.success),
                  _Badge(label: 'REST API', color: AppColors.info),
                  _Badge(label: 'Permissions', color: AppColors.warning),
                  _Badge(label: 'Themes', color: const Color(0xFF7B1FA2)),
                  _Badge(label: 'Platform Ch.', color: const Color(0xFFE91E63)),
                ]),
                const SizedBox(height: 20),
                Text('Built for AI Migration Framework Testing', style: theme.textTheme.labelSmall),
              ]),
            ),
          ),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOption({required this.icon, required this.title, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      leading: Icon(icon, color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface.withValues(alpha: 0.5)),
      title: Text(title, style: TextStyle(fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal)),
      trailing: isSelected ? Icon(Icons.check_circle, color: theme.colorScheme.primary) : null,
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      selectedTileColor: theme.colorScheme.primary.withValues(alpha: 0.05),
      selected: isSelected,
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
