import 'package:flutter/material.dart';
import 'package:weather_app/models/weather.dart';
import 'package:weather_app/services/weather_service.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Weather App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _searchController = TextEditingController();
  late Future<Weather> _weatherFuture;
  String _currentCity = 'Manila'; // Default city

  @override
  void initState() {
    super.initState();
    _weatherFuture = WeatherService.getWeather(_currentCity);
  }

  void _searchCity() {
    if (_searchController.text.isNotEmpty) {
      setState(() {
        _currentCity = _searchController.text;
        _weatherFuture = WeatherService.getWeather(_currentCity);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Search city (e.g. Makati)',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.black54),
          ),
          onSubmitted: (_) => _searchCity(), // Search when 'Enter' is pressed
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _searchCity,
          ),
        ],
      ),
      body: Center(
        child: FutureBuilder<Weather>(
          future: _weatherFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            } else if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 60),
                    const SizedBox(height: 10),
                    Text(
                      'Could not find "$_currentCity". Try another city!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              );
            } else if (snapshot.hasData) {
              return WeatherDisplay(weather: snapshot.data!);
            }
            return const Text('No data found');
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            _weatherFuture = WeatherService.getWeather(_currentCity);
          });
        },
        child: const Icon(Icons.refresh),
      ),
    );
  }
}

class WeatherDisplay extends StatelessWidget {
  final Weather weather;
  const WeatherDisplay({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      margin: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              weather.city,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            Text(
              '${weather.temperature.toStringAsFixed(1)}°C',
              style: const TextStyle(fontSize: 64, color: Colors.blueAccent),
            ),
            Text(
              weather.description.toUpperCase(),
              style: const TextStyle(fontSize: 18, color: Colors.blueGrey),
            ),
            const Divider(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDetail(Icons.water_drop, 'Humidity', '${weather.humidity}%'),
                _buildDetail(Icons.air, 'Wind', '${weather.windSpeed} m/s'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetail(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.blueGrey),
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}