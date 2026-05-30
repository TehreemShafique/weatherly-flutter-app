import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'weather_details.dart';
import 'forecast_screen.dart';
import 'analytics_screen.dart';
import '../widgets/weather_card.dart';
import '../api/weather_api.dart';
import '../api/unsplash_api.dart';
import '../services/timezone_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  final TextEditingController _cityController = TextEditingController();
  Map<String, String>? _weatherData;
  bool _isLoading = false;
  String? _cityImageUrl;
  DateTime? _cityLocalTime; // NEW: Store city's local time

  @override
  void initState() {
    super.initState();
    _fadeController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> fetchWeather(String city) async {
    if (city.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a city name")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Fetch weather data
      final data = await WeatherApi.fetchWeather(city);

      // Get city coordinates
      final lat = double.parse(data['lat']!);
      final lon = double.parse(data['lon']!);

      // Calculate local time
      final localTime = TimezoneHelper.getLocalTime(lat, lon);
      final isNight = TimezoneHelper.isNightTime(localTime);

      // Fetch city image based on time of day
      final imageUrl = await UnsplashApi.getCityImage(city, isNight);

      setState(() {
        _weatherData = data;
        _cityImageUrl = imageUrl;
        _cityLocalTime = localTime;
        _isLoading = false;
      });

      // Save weather data to Firebase Realtime Database
      await saveWeatherToFirebase(
        data['city']!,
        int.parse(data['temperature']!.replaceAll('°C', '')),
        data['condition']!,
      );

    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not fetch weather: ${e.toString()}")),
      );
    }
  }

  Future<void> saveWeatherToFirebase(String city, int temp, String condition) async {
    final databaseRef = FirebaseDatabase.instance.ref('weather_history');
    await databaseRef.push().set({
      'city': city,
      'temperature': temp,
      'condition': condition,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  @override
  Widget build(BuildContext context) {
    final cityInput = _cityController.text.trim().isEmpty
        ? 'Islamabad'
        : _cityController.text.trim();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Weatherly 🌤️'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Background Image
          if (_cityImageUrl != null)
            Positioned.fill(
              child: Image.network(
                _cityImageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade300, Colors.indigo.shade700],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  );
                },
              ),
            ),

          // Gradient overlay for better text readability
          if (_cityImageUrl != null)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.5),
                      Colors.black.withOpacity(0.7),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

          // Default gradient background (when no image)
          if (_cityImageUrl == null)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade300, Colors.indigo.shade700],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

          // Main Content
          FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 50),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 80),

                  // LOCAL TIME DISPLAY (NEW)
                  if (_cityLocalTime != null && _weatherData != null)
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${_weatherData!['city']} Local Time',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            TimezoneHelper.formatTime(_cityLocalTime!),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            TimezoneHelper.getTimePeriod(_cityLocalTime!),
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  TextField(
                    controller: _cityController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.3),
                      prefixIcon:
                      const Icon(Icons.location_city, color: Colors.white),
                      hintText: "Enter City Name",
                      hintStyle: const TextStyle(color: Colors.white70),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.8),
                      foregroundColor: Colors.indigo,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () => fetchWeather(cityInput),
                    child: _isLoading
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.indigo,
                        strokeWidth: 2,
                      ),
                    )
                        : const Text("Get Weather"),
                  ),
                  const SizedBox(height: 50),
                  _weatherData != null
                      ? WeatherCard(
                    city: _weatherData!['city']!,
                    temperature: _weatherData!['temperature']!,
                    condition: _weatherData!['condition']!,
                    icon: _mapConditionToIcon(_weatherData!['condition']!),
                  )
                      : const SizedBox(),
                  const SizedBox(height: 30),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.info_outline),
                    label: const Text("View Weather Details"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.85),
                      foregroundColor: Colors.indigo,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: _weatherData != null
                        ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => WeatherDetail(
                            city: _weatherData!['city']!,
                            temperature: _weatherData!['temperature']!,
                            condition: _weatherData!['condition']!,
                          ),
                        ),
                      );
                    }
                        : null,
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: const Text("View 5-Day Forecast"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.85),
                      foregroundColor: Colors.indigo,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ForecastScreen(cityName: cityInput),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.analytics),
                    label: const Text("View Weather Analytics"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.85),
                      foregroundColor: Colors.indigo,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () {
                      if (_weatherData != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AnalyticsScreen(city: cityInput),
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _mapConditionToIcon(String condition) {
    switch (condition.toLowerCase()) {
      case "clear":
      case "sunny":
        return Icons.wb_sunny;
      case "clouds":
      case "cloudy":
        return Icons.cloud;
      case "rain":
      case "drizzle":
        return Icons.grain;
      case "thunderstorm":
      case "storm":
        return Icons.thunderstorm;
      case "snow":
        return Icons.ac_unit;
      default:
        return Icons.wb_sunny;
    }
  }
}