import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/models/weather.dart';

void main() {
  group('Weather Model', () {
    test('should create a Weather instance from a realistic Manila OpenWeatherMap JSON', () {
      // 1. Arrange: Realistic Manila JSON response from OpenWeatherMap
      final Map<String, dynamic> json = {
        "coord": {"lon": 120.9822, "lat": 14.6042},
        "weather": [
          {"id": 803, "main": "Clouds", "description": "broken clouds", "icon": "04d"}
        ],
        "base": "stations",
        "main": {
          "temp": 31.5,
          "feels_like": 35.2,
          "temp_min": 30.0,
          "temp_max": 33.0,
          "pressure": 1008,
          "humidity": 65
        },
        "visibility": 10000,
        "wind": {"speed": 4.12, "deg": 240},
        "clouds": {"all": 75},
        "dt": 1692865200,
        "sys": {
          "type": 1,
          "id": 8160,
          "country": "PH",
          "sunrise": 1692827150,
          "sunset": 1692871950
        },
        "timezone": 28800,
        "id": 1701668,
        "name": "Manila",
        "cod": 200
      };

      // 2. Act
      final weather = Weather.fromJson(json);

      // 3. Assert
      expect(weather.city, 'Manila');
      expect(weather.temperature, 31.5);
      expect(weather.description, 'broken clouds');
      expect(weather.humidity, 65);
      expect(weather.windSpeed, 4.12);
    });

    test('should handle missing values with defaults', () {
      final Map<String, dynamic> incompleteJson = {
        "name": "Unknown City",
        "main": {"temp": 25.0, "humidity": 50},
        "wind": {"speed": 5.0},
        "weather": [
          {"description": "clear sky"}
        ]
      };

      final weather = Weather.fromJson(incompleteJson);

      expect(weather.city, "Unknown City");
      expect(weather.temperature, 25.0);
    });
  });
}