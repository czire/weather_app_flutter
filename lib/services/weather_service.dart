import 'dart:convert';

import 'package:weather_app_czire/models/weather_model.dart';
import 'package:http/http.dart' as http;

class WeatherService {
    final String apiKey = '646045800d68d718c9e74f0643d1c157';
    final String baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

    Future<WeatherModel> fetchWeather(String city) async {
        final url = '$baseUrl?q=$city&appid=$apiKey&units=metric';
        final response = await http.get(Uri.parse(url));

        if (response.statusCode == 200) {
            return WeatherModel.fromJson(json.decode(response.body));
        } else {
            throw Exception('Failed to load weather data');
        }
    }
}