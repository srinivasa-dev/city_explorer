import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../model/weather_model.dart';
import '../repository/weather_repository.dart';

// ── Events ──
abstract class WeatherEvent extends Equatable {
  const WeatherEvent();

  @override
  List<Object?> get props => [];
}

class SearchCities extends WeatherEvent {
  final String query;
  const SearchCities(this.query);

  @override
  List<Object?> get props => [query];
}

class FetchWeather extends WeatherEvent {
  final double latitude;
  final double longitude;
  final String cityName;

  const FetchWeather({
    required this.latitude,
    required this.longitude,
    required this.cityName,
  });

  @override
  List<Object?> get props => [latitude, longitude, cityName];
}

class FetchWeatherByLocation extends WeatherEvent {}

// ── States ──
abstract class WeatherState extends Equatable {
  const WeatherState();

  @override
  List<Object?> get props => [];
}

class WeatherInitial extends WeatherState {}

class WeatherLoading extends WeatherState {}

class CitiesLoaded extends WeatherState {
  final List<GeoCity> cities;
  const CitiesLoaded(this.cities);

  @override
  List<Object?> get props => [cities];
}

class WeatherLoaded extends WeatherState {
  final WeatherData weather;
  final String cityName;

  const WeatherLoaded({required this.weather, required this.cityName});

  @override
  List<Object?> get props => [weather, cityName];
}

class WeatherError extends WeatherState {
  final String message;
  const WeatherError(this.message);

  @override
  List<Object?> get props => [message];
}

// ── BLoC ──
class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final WeatherRepository _repository;

  WeatherBloc({WeatherRepository? repository})
      : _repository = repository ?? WeatherRepository(),
        super(WeatherInitial()) {
    on<SearchCities>(_onSearchCities);
    on<FetchWeather>(_onFetchWeather);
    on<FetchWeatherByLocation>(_onFetchWeatherByLocation);
  }

  Future<void> _onSearchCities(
      SearchCities event, Emitter<WeatherState> emit) async {
    if (event.query.trim().length < 2) {
      emit(WeatherInitial());
      return;
    }

    emit(WeatherLoading());
    try {
      final cities = await _repository.searchCities(event.query);
      emit(CitiesLoaded(cities));
    } catch (e) {
      emit(WeatherError(e.toString()));
    }
  }

  Future<void> _onFetchWeather(
      FetchWeather event, Emitter<WeatherState> emit) async {
    emit(WeatherLoading());
    try {
      final weather = await _repository.getWeather(
        latitude: event.latitude,
        longitude: event.longitude,
      );
      emit(WeatherLoaded(weather: weather, cityName: event.cityName));
    } catch (e) {
      emit(WeatherError(e.toString()));
    }
  }

  Future<void> _onFetchWeatherByLocation(
      FetchWeatherByLocation event, Emitter<WeatherState> emit) async {
    emit(WeatherLoading());
    try {
      // Try to get location — this will be handled by the view
      // which passes coordinates after getting permission
      emit(const WeatherError('Please use the location button to grant access first.'));
    } catch (e) {
      emit(WeatherError(e.toString()));
    }
  }
}
