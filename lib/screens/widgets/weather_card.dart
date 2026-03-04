import 'package:flutter/material.dart';
import 'package:weather_app_czire/models/weather_model.dart';

class WeatherCard extends StatelessWidget {
  final WeatherModel? weather;
  final bool isCelsius;
  final VoidCallback? onTap;

  const WeatherCard({
    super.key,
    required this.weather,
    required this.isCelsius,
    this.onTap,
  });

  double _getDisplayTemp() {
    if (weather == null) return 0.0;
    if (isCelsius) return weather!.temperature;
    return (weather!.temperature * 9 / 5) + 32;
  }

  String _getWeatherIcon(String description) {
    final desc = description.toLowerCase();

    if (desc.contains('clear')) return '☀️';
    if (desc.contains('cloud')) return '⛅';
    if (desc.contains('rain')) return '🌧️';
    if (desc.contains('storm')) return '⛈️';
    if (desc.contains('snow')) return '❄️';
    if (desc.contains('mist') || desc.contains('fog')) return '🌫️';
    return '🌡️';
  }

  @override
  Widget build(BuildContext context) {
    if (weather == null) {
      return const Center(child: Text('No weather data available'));
    }

    return SizedBox(
      width: double.infinity,
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: GestureDetector(
            onTap: onTap,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  weather!.cityName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _getWeatherIcon(weather!.description),
                  style: const TextStyle(fontSize: 60),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_getDisplayTemp().toStringAsFixed(1)}${isCelsius ? '°C' : '°F'}',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  weather!.description,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  'Humidity: ${weather!.humidity}%',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
