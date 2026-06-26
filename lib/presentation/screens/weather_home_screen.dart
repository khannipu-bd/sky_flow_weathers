import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/repositories/weather_repository_impl.dart';
import '../../data/models/weather_model.dart';
import '../../domain/repositories/weather_repository.dart';

class WeatherHomeScreen extends StatefulWidget {
  const WeatherHomeScreen({super.key});

  @override
  State<WeatherHomeScreen> createState() => _WeatherHomeScreenState();
}

class _WeatherHomeScreenState extends State<WeatherHomeScreen> {
  // Injecting the repository implementation via the domain interface
  final WeatherRepository _weatherRepository = WeatherRepositoryImpl();
  final TextEditingController _cityController = TextEditingController();

  WeatherModel? _weather;
  bool _isLoading = false;
  String _errorMessage = '';

  /// Fetches weather data dynamically using the repository
  Future<void> _fetchWeather(String cityName) async {
    if (cityName.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _weather = null;
    });

    try {
      final result = await _weatherRepository.getWeather(cityName);
      setState(() {
        _weather = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        // Cleaning the exception message to show clean text to user
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SkyFlow Weather',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search Bar for City Input
            TextField(
              controller: _cityController,
              decoration: InputDecoration(
                hintText: 'Enter city name (e.g., Dhaka, London)',
                prefixIcon: const Icon(Icons.search, color: Colors.blueAccent),
                suffixIcon: IconButton(
                  icon: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.blueAccent,
                  ),
                  onPressed: () => _fetchWeather(_cityController.text),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Colors.blueAccent,
                    width: 2,
                  ),
                ),
              ),
              onSubmitted: (value) => _fetchWeather(value),
            ),
            const SizedBox(height: 24),

            // Conditional UI Rendering using Ternary Operators
            Expanded(
              child: Center(
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.blueAccent)
                    : _errorMessage.isNotEmpty
                    ? Text(
                        _errorMessage,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      )
                    : _weather == null
                    ? const Text(
                        'Search for a city to get weather details!',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      )
                    : _buildWeatherCard(), // Separate widget for clean code
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherCard() {
    // Formatting current date (e.g., Saturday, Jun 27)
    final String formattedDate = DateFormat(
      'EEEE, MMM d',
    ).format(DateTime.now());
    // Formatting current time (e.g., 12:15 AM)
    final String formattedTime = DateFormat('jm').format(DateTime.now());

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20.0),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.blueAccent.shade100, Colors.blueAccent.shade400],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _weather!.cityName,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),

            // Displays real-time Date and Time
            Text(
              '$formattedDate | $formattedTime',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 16),
            Text(
              '${_weather!.temperature.toStringAsFixed(1)}°C',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            Text(
              _weather!.condition,
              style: const TextStyle(
                fontSize: 20,
                fontStyle: FontStyle.italic,
                color: Colors.white70,
              ),
            ),
            const Divider(color: Colors.white30, height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildWeatherDetailItem(
                  Icons.water_drop,
                  'Humidity',
                  '${_weather!.humidity}%',
                ),
                _buildWeatherDetailItem(
                  Icons.air,
                  'Wind',
                  '${_weather!.windSpeed} m/s',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherDetailItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
