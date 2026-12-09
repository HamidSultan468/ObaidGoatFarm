import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../accounting/accounting_controller.dart';
import '../api/api_client.dart';
import '../auth/auth_controller.dart';

class CurrentWeather {
  const CurrentWeather({required this.temperatureC, required this.humidityPercent, required this.condition});
  final int temperatureC;
  final int humidityPercent;
  final String condition;

  factory CurrentWeather.fromJson(Map<String, dynamic> json) => CurrentWeather(
    temperatureC: json['temperatureC'] as int,
    humidityPercent: json['humidityPercent'] as int,
    condition: json['condition'] as String,
  );
}

class DailyWeather {
  const DailyWeather({required this.date, required this.maxTemperatureC, required this.minTemperatureC, required this.precipitationChancePercent, required this.condition});
  final DateTime date;
  final int maxTemperatureC;
  final int minTemperatureC;
  final int precipitationChancePercent;
  final String condition;

  factory DailyWeather.fromJson(Map<String, dynamic> json) => DailyWeather(
    date: DateTime.parse(json['date'] as String),
    maxTemperatureC: json['maxTemperatureC'] as int,
    minTemperatureC: json['minTemperatureC'] as int,
    precipitationChancePercent: json['precipitationChancePercent'] as int,
    condition: json['condition'] as String,
  );
}

class WeatherForecast {
  const WeatherForecast({required this.location, required this.current, required this.daily});
  final String location;
  final CurrentWeather current;
  final List<DailyWeather> daily;

  factory WeatherForecast.fromJson(Map<String, dynamic> json) => WeatherForecast(
    location: json['location'] as String,
    current: CurrentWeather.fromJson(json['current'] as Map<String, dynamic>),
    daily: (json['daily'] as List).map((d) => DailyWeather.fromJson(d as Map<String, dynamic>)).toList(),
  );
}

class WeatherRepository {
  WeatherRepository(this._apiClient);
  final ApiClient _apiClient;

  String _base(String workspaceId) => '/workspaces/$workspaceId/weather';

  /// Null when no location is set yet (backend 404).
  Future<WeatherForecast?> getForecast(String workspaceId) async {
    try {
      final response = await _apiClient.raw.get(_base(workspaceId));
      return WeatherForecast.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<WeatherForecast> setLocation(String workspaceId, String location) async {
    final response = await _apiClient.raw.put('${_base(workspaceId)}/location', data: {'location': location});
    return WeatherForecast.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> clearLocation(String workspaceId) async {
    await _apiClient.raw.delete('${_base(workspaceId)}/location');
  }
}

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) => WeatherRepository(ref.watch(apiClientProvider)));

final weatherForecastProvider = FutureProvider<WeatherForecast?>((ref) {
  final workspaceId = requireWorkspaceId(ref);
  return ref.read(weatherRepositoryProvider).getForecast(workspaceId);
});
