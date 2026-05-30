import 'package:flutter/material.dart';
import '../api/weather_api.dart';

class ForecastScreen extends StatefulWidget {
  final String cityName;
  const ForecastScreen({super.key, required this.cityName});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  List<Map<String, String>> forecast = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchForecast();
  }

  Future<void> fetchForecast() async {
    try {
      final data = await WeatherApi.fetch7DayForecast(widget.cityName);
      setState(() {
        forecast = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not fetch forecast. Try again.")),
      );
    }
  }

  String mapWeekday(int weekday) {
    switch (weekday) {
      case 1:
        return 'Mon';
      case 2:
        return 'Tue';
      case 3:
        return 'Wed';
      case 4:
        return 'Thu';
      case 5:
        return 'Fri';
      case 6:
        return 'Sat';
      case 7:
        return 'Sun';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("5-Day Forecast - ${widget.cityName}"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: forecast.length,
        itemBuilder: (context, index) {
          final dayData = forecast[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              leading: Icon(
                _mapConditionToIcon(dayData['condition']!),
                color: Colors.blueAccent,
              ),
              title: Text(dayData['day']!),
              subtitle: Text(dayData['condition']!),
              trailing: Text(dayData['temperature']!),
            ),
          );
        },
      ),
    );
  }

  IconData _mapConditionToIcon(String condition) {
    switch (condition.toLowerCase()) {
      case "sunny":
        return Icons.wb_sunny;
      case "clouds":
      case "cloudy":
        return Icons.cloud;
      case "rain":
        return Icons.grain;
      case "storm":
      case "thunderstorm":
        return Icons.thunderstorm;
      case "snow":
        return Icons.ac_unit;
      default:
        return Icons.wb_sunny;
    }
  }
}
