import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

enum WeatherState { idle, loading, loaded, error }

class WeatherProvider with ChangeNotifier {
  final WeatherService _service = WeatherService();
  WeatherState state = WeatherState.idle;
  Weather? weather;
  String? errorMessage;

  Future<void> fetchWeather(String city) async {
    state = WeatherState.loading;
    notifyListeners();

    try {
      weather = await _service.fetchWeather(city);
      state = WeatherState.loaded;
    } catch (e) {
      errorMessage = e.toString();
      state = WeatherState.error;
    }

    notifyListeners();
  }
}
