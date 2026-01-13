import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart'; // Required for kIsWeb
import '../models/weather.dart';

class WeatherService {
  static const apiKey = '3f0618171b80a75b7b28845a34439ef5';
  static const baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  static Future<Weather> getWeather(String cityName) async {
    try {
      // 1. Changed 'final' to 'String' so we can modify it
      String url = '$baseUrl?q=$cityName&appid=$apiKey&units=metric';

      // 2. Fixed 'kisWeb' to 'kIsWeb' (case sensitive)
      if (kIsWeb) {
        // 3. Fixed proxy URL syntax (added //)
        url = 'https://corsproxy.io/?' + Uri.encodeComponent(url);
      }

      final http.Response response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        // Ensure this matches your model method name 'fromJson'
        return Weather.fromJson(data);
      } else if (response.statusCode == 404) {
        throw Exception('City not found');
      } else {
        throw Exception('Failed to load weather data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to connect to weather service: $e');
    }
  }
}