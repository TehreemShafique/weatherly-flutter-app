import 'package:flutter/material.dart';
import '../services/ai_recommendation.dart';

class WeatherDetail extends StatelessWidget {
  final String city;
  final String condition;
  final String temperature;

  const WeatherDetail({
    super.key,
    required this.city,
    required this.condition,
    required this.temperature,
  });

  @override
  Widget build(BuildContext context) {
    // Convert temperature "32°C" → 32
    final int tempValue =
    int.parse(temperature.replaceAll('°C', ''));

    return Scaffold(
      backgroundColor: Colors.blueGrey[50],
      appBar: AppBar(
        title: const Text('Weather Details'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 30),

            // Weather Icon
            Icon(
              _mapConditionToIcon(condition),
              size: 100,
              color: Colors.lightBlueAccent,
            ),

            const SizedBox(height: 20),

            // City Name
            Text(
              city,
              style: const TextStyle(
                  fontSize: 25, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            // Condition + Temperature
            Text(
              '$condition - $temperature',
              style: const TextStyle(
                  fontSize: 20, color: Colors.black54),
            ),

            const SizedBox(height: 40),

            // Weather Detail Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  DetailRow(
                    icon: Icons.thermostat,
                    label: "Temperature",
                    value: temperature,
                  ),
                  DetailRow(
                    icon: Icons.cloud,
                    label: "Condition",
                    value: condition,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Recommendation",
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Text(
              weatherRecommendation(tempValue, condition),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),

            const Spacer(),

            ElevatedButton.icon(
              icon: const Icon(Icons.arrow_back),
              label: const Text("Back to Home"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  // Map condition to icon
  IconData _mapConditionToIcon(String condition) {
    switch (condition.toLowerCase()) {
      case "sunny":
      case "clear":
        return Icons.wb_sunny;
      case "cloudy":
      case "clouds":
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

class DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const DetailRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueAccent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 16),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
