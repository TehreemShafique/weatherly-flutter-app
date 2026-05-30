import 'package:flutter/material.dart';

class WeatherCard extends StatelessWidget {
  final String city;
  final String condition;
  final String temperature;
  final IconData icon;

  const WeatherCard({
    super.key,
    required this.city,
    required this.condition,
    required this.temperature,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 100, color: Colors.yellowAccent),
          const SizedBox(height: 10),
          Text(
            temperature,
            style: const TextStyle(
                fontSize: 60, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          Text(
            condition,
            style: const TextStyle(fontSize: 22, color: Colors.white70),
          ),
          Text(
            city,
            style: const TextStyle(
                fontSize: 18, color: Colors.white70, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}
