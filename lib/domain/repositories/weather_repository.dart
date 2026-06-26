import '../../data/models/weather_model.dart';

/// [WeatherRepository] is a abstract interface that defines the contract
abstract class WeatherRepository {
  /// Fetches weather data for a specific [cityName].
  Future<WeatherModel> getWeather(String cityName);
}
