import 'package:flutter/material.dart';
import '../services/analytics_service.dart';

class AnalyticsScreen extends StatefulWidget {
  final String city;

  const AnalyticsScreen({super.key, required this.city});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final AnalyticsService _analyticsService = AnalyticsService();

  List<int> temperatures = [];
  bool isLoading = true;

  double average = 0;
  int maxTemp = 0;
  int minTemp = 0;
  String trend = "";

  @override
  void initState() {
    super.initState();
    loadAnalytics();
  }

  Future<void> loadAnalytics() async {
    try {
      temperatures =
      await _analyticsService.fetchLast7Temps(widget.city);

      if (temperatures.isNotEmpty) {
        average = _analyticsService.averageTemp(temperatures);
        maxTemp = _analyticsService.maxTemp(temperatures);
        minTemp = _analyticsService.minTemp(temperatures);
        trend = _analyticsService.temperatureTrend(temperatures);
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to load analytics")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Weather Analytics - ${widget.city}"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : temperatures.isEmpty
          ? const Center(
        child: Text(
          "Not enough data for analytics.\nSearch weather multiple times.",
          textAlign: TextAlign.center,
        ),
      )
          : Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _analyticsCard(
              title: "Average Temperature",
              value: "${average.toStringAsFixed(1)} °C",
              icon: Icons.thermostat,
            ),
            _analyticsCard(
              title: "Maximum Temperature",
              value: "$maxTemp °C",
              icon: Icons.arrow_upward,
            ),
            _analyticsCard(
              title: "Minimum Temperature",
              value: "$minTemp °C",
              icon: Icons.arrow_downward,
            ),
            _analyticsCard(
              title: "Temperature Trend",
              value: trend,
              icon: Icons.trending_up,
            ),
          ],
        ),
      ),
    );
  }

  Widget _analyticsCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.indigo, size: 30),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
