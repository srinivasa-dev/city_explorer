import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_utils.dart';
import '../bloc/weather_bloc.dart';
import '../model/weather_model.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _useMyLocation(BuildContext context) async {
    final status = await Permission.locationWhenInUse.request();
    if (!status.isGranted) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location permission denied')));
      }
      return;
    }
    try {
      final position = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 10)));
      if (context.mounted) {
        context.read<WeatherBloc>().add(FetchWeather(latitude: position.latitude, longitude: position.longitude, cityName: 'My Location'));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to get location: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider(
      create: (_) => WeatherBloc(),
      child: Builder(builder: (context) {
        return Scaffold(
          appBar: AppBar(title: const Text(AppStrings.weatherTitle)),
          body: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(hintText: AppStrings.weatherSearchHint, prefixIcon: const Icon(Icons.search)),
                    onSubmitted: (query) {
                      if (query.trim().isNotEmpty) {
                        context.read<WeatherBloc>().add(SearchCities(query));
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () => _useMyLocation(context),
                  icon: const Icon(Icons.my_location),
                  tooltip: AppStrings.weatherUseLocation,
                ),
              ]),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: BlocBuilder<WeatherBloc, WeatherState>(
                builder: (context, state) {
                  if (state is WeatherLoading) return const Center(child: CircularProgressIndicator());
                  if (state is WeatherError) return Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(state.message, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center)));
                  if (state is CitiesLoaded) return _CityList(cities: state.cities);
                  if (state is WeatherLoaded) return _WeatherDisplay(weather: state.weather, cityName: state.cityName);
                  return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.cloud_outlined, size: 80, color: theme.colorScheme.onSurface.withValues(alpha: 0.2)),
                    const SizedBox(height: 16),
                    Text(AppStrings.weatherEmpty, style: theme.textTheme.bodyMedium),
                  ]));
                },
              ),
            ),
          ]),
        );
      }),
    );
  }
}

class _CityList extends StatelessWidget {
  final List<GeoCity> cities;
  const _CityList({required this.cities});

  @override
  Widget build(BuildContext context) {
    if (cities.isEmpty) return const Center(child: Text('No cities found'));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: cities.length,
      itemBuilder: (context, index) {
        final city = cities[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.location_city),
            title: Text(city.name),
            subtitle: Text(city.displayName),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              context.read<WeatherBloc>().add(FetchWeather(latitude: city.latitude, longitude: city.longitude, cityName: city.displayName));
            },
          ),
        );
      },
    );
  }
}

class _WeatherDisplay extends StatelessWidget {
  final WeatherData weather;
  final String cityName;
  const _WeatherDisplay({required this.weather, required this.cityName});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Current weather card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: isDark ? AppColors.cardGradientDark : AppColors.primaryGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: AppColors.primaryGradient.first.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 6))],
          ),
          child: Column(children: [
            Text(cityName, style: theme.textTheme.titleLarge?.copyWith(color: Colors.white)),
            const SizedBox(height: 8),
            Text(weather.current.icon, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 8),
            Text('${weather.current.temperature.toStringAsFixed(1)}°C', style: theme.textTheme.displayLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
            Text(weather.current.description, style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.9))),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              _WeatherStat(icon: Icons.water_drop, label: 'Humidity', value: '${weather.current.humidity}%'),
              _WeatherStat(icon: Icons.air, label: 'Wind', value: '${weather.current.windSpeed.toStringAsFixed(1)} km/h'),
              _WeatherStat(icon: Icons.thermostat, label: 'Feels', value: AppUtils.formatTemperature(weather.current.temperature)),
            ]),
          ]),
        ),
        const SizedBox(height: 20),
        // Daily summary
        Card(
          child: Padding(padding: const EdgeInsets.all(16), child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            Column(children: [Text('Min', style: theme.textTheme.bodySmall), Text('${weather.dailyMinTemp.toStringAsFixed(1)}°', style: theme.textTheme.titleLarge?.copyWith(color: AppColors.info))]),
            Column(children: [Text('Avg', style: theme.textTheme.bodySmall), Text('${weather.dailyAvgTemp.toStringAsFixed(1)}°', style: theme.textTheme.titleLarge)]),
            Column(children: [Text('Max', style: theme.textTheme.bodySmall), Text('${weather.dailyMaxTemp.toStringAsFixed(1)}°', style: theme.textTheme.titleLarge?.copyWith(color: AppColors.warning))]),
          ])),
        ),
        const SizedBox(height: 20),
        Text(AppStrings.weatherHourly, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: weather.hourly.length,
            itemBuilder: (context, index) {
              final h = weather.hourly[index];
              return Container(
                width: 72,
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: theme.cardTheme.color, borderRadius: BorderRadius.circular(12), border: Border.all(color: theme.dividerTheme.color ?? Colors.transparent)),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(h.hourLabel, style: theme.textTheme.labelSmall),
                  const SizedBox(height: 4),
                  Text(_weatherCodeEmoji(h.weatherCode), style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 4),
                  Text('${h.temperature.toStringAsFixed(0)}°', style: theme.textTheme.titleSmall),
                ]),
              );
            },
          ),
        ),
      ]),
    );
  }

  String _weatherCodeEmoji(int code) {
    if (code == 0) return '☀️';
    if (code <= 3) return '⛅';
    if (code <= 48) return '🌫️';
    if (code <= 67) return '🌧️';
    if (code <= 77) return '❄️';
    if (code <= 82) return '🌧️';
    return '⛈️';
  }
}

class _WeatherStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _WeatherStat({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Icon(icon, color: Colors.white.withValues(alpha: 0.8), size: 20),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
      Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 11)),
    ]);
  }
}
