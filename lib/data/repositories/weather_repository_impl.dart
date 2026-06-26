import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/repositories/weather_repository.dart';
import '../models/weather_model.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  @override
  Future<WeatherModel> getWeather(String cityName) async {
    final Uri geocodeUrl = Uri.parse(
      'https://geocoding-api.open-meteo.com/v1/search?name=$cityName&count=1&language=en&format=json',
    );

    try {
      final geocodeResponse = await http.get(geocodeUrl);

      if (geocodeResponse.statusCode == 200) {
        final Map<String, dynamic> geocodeData = json.decode(
          geocodeResponse.body,
        );

        if (geocodeData['results'] == null ||
            (geocodeData['results'] as List).isEmpty) {
          throw Exception('City not found. Please try another name.');
        }

        final firstResult = geocodeData['results'][0];
        final double lat = firstResult['latitude'];
        final double lon = firstResult['longitude'];
        final String formattedCityName = firstResult['name'];

        final Uri weatherUrl = Uri.parse(
          'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m',
        );

        final weatherResponse = await http.get(weatherUrl);

        if (weatherResponse.statusCode == 200) {
          final Map<String, dynamic> weatherData = json.decode(
            weatherResponse.body,
          );
          final currentData = weatherData['current'];

          return WeatherModel(
            cityName: formattedCityName,
            temperature: (currentData['temperature_2m'] as num).toDouble(),
            condition: _mapWeatherCodeToCondition(currentData['weather_code']),
            humidity: (currentData['relative_humidity_2m'] as num).toInt(),
            windSpeed: (currentData['wind_speed_10m'] as num).toDouble(),
          );
        } else {
          throw Exception('Failed to load weather data');
        }
      } else {
        throw Exception('Failed to fetch city coordinates');
      }
    } on http.ClientException {
      throw Exception('No Internet connection. Please check your network.');
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  String _mapWeatherCodeToCondition(int code) {
    if (code == 0) return 'Clear Sky';
    if (code >= 1 && code <= 3) return 'Partly Cloudy';
    if (code >= 45 && code <= 48) return 'Foggy';
    if (code >= 51 && code <= 67) return 'Drizzling/Rainy';
    if (code >= 71 && code <= 77) return 'Snowy';
    if (code >= 80 && code <= 82) return 'Rain Showers';
    return 'Cloudy';
  }
}
