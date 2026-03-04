import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app_czire/models/weather_model.dart';
import 'package:weather_app_czire/screens/widgets/error_message.dart';
import 'package:weather_app_czire/screens/widgets/weather_card.dart';
import 'package:weather_app_czire/services/weather_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _service = WeatherService();
  final TextEditingController _controller = TextEditingController();
  WeatherModel? _weather;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isCelsius = true;

  @override
  void initState() {
    super.initState();
    _loadLastCity();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveLastCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_city', city);
  }

  Future<void> _loadLastCity() async {
    final prefs = await SharedPreferences.getInstance();
    final lastCity = prefs.getString('last_city');
    if (lastCity != null) {
      _controller.text = lastCity;
    }
  }

  Future<void> _fetchWeather() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final weather = await _service.fetchWeather(_controller.text);
      await _saveLastCity(_controller.text);
      setState(() {
        _weather = weather;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Color _getBackgroundColor(String description) {
    final desc = description.toLowerCase();

    if (desc.contains('clear')) return const Color(0xFF87CEEB);
    if (desc.contains('cloud')) return const Color(0xFFB0BEC5);
    if (desc.contains('rain')) return const Color(0xFF546E7A);
    if (desc.contains('storm')) return const Color(0xFF37474F);
    if (desc.contains('snow')) return const Color(0xFFE3F2FD);
    if (desc.contains('mist') || desc.contains('fog')) {
      return const Color(0xFFCFD8DC);
    }
    return const Color(0xFF87CEEB);
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _weather != null
        ? _getBackgroundColor(_weather!.description)
        : const Color(0xFF87CEEB);
    return AnimatedContainer(
      duration: const Duration(seconds: 1),
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          title: const Text('Weather App'),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _isCelsius = !_isCelsius;
                  });
                },
                child: Chip(label: Text(_isCelsius ? '°C' : '°F')),
              ),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  labelText: 'Enter city name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isLoading ? null : _fetchWeather,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Search'),
              ),
              const SizedBox(height: 20),
              if (_isLoading)
                Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text(
                      'Fetching weather...',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              if (_errorMessage != null)
                ErrorMessage(errorMessage: _errorMessage!),
              const SizedBox(height: 20),
              if (_weather != null)
                WeatherCard(weather: _weather, isCelsius: _isCelsius),
            ],
          ),
        ),
      ),
    );
  }
}
