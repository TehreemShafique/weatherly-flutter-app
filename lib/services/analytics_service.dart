import 'package:firebase_database/firebase_database.dart';

class AnalyticsService {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  Future<List<int>> fetchLast7Temps(String city) async {
    try {
      final snapshot = await _database.child('weather_history').get();

      if (!snapshot.exists) {
        return [];
      }

      // Get all records and filter by city
      List<Map<String, dynamic>> records = [];

      final data = snapshot.value as Map<dynamic, dynamic>;
      data.forEach((key, value) {
        final record = Map<String, dynamic>.from(value as Map);
        if (record['city'] == city) {
          records.add(record);
        }
      });

      // Sort by timestamp (descending - newest first)
      records.sort((a, b) => (b['timestamp'] as int).compareTo(a['timestamp'] as int));

      // Take last 7 records and extract temperatures
      return records
          .take(7)
          .map((record) => record['temperature'] as int)
          .toList();
    } catch (e) {
      print("Error fetching temperatures: $e");
      return [];
    }
  }

  /// Calculate average temperature
  double averageTemp(List<int> temps) {
    if (temps.isEmpty) return 0;
    return temps.reduce((a, b) => a + b) / temps.length;
  }

  /// Get maximum temperature
  int maxTemp(List<int> temps) {
    if (temps.isEmpty) return 0;
    return temps.reduce((a, b) => a > b ? a : b);
  }

  /// Get minimum temperature
  int minTemp(List<int> temps) {
    if (temps.isEmpty) return 0;
    return temps.reduce((a, b) => a < b ? a : b);
  }

  /// Detect temperature trend
  String temperatureTrend(List<int> temps) {
    if (temps.length < 2) {
      return "Not enough data";
    }

    return temps.first > temps.last
        ? "Temperature is increasing 📈"
        : "Temperature is decreasing 📉";
  }
}