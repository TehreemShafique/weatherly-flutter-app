import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherApi {
  static const String apiKey = "f9c0178211c37740bd623a21543a80dd";

  // Fetch current weather by city name
  static Future<Map<String, String>> fetchWeather(String city) async {
    final url = Uri.parse(
      "https://api.openweathermap.org/data/2.5/weather"
          "?q=$city&appid=$apiKey&units=metric",
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return {
        "city": data['name'],
        "temperature": "${data['main']['temp'].toInt()}°C",
        "condition": data['weather'][0]['main'],
        "icon": data['weather'][0]['icon'],
        "lat": data['coord']['lat'].toString(),
        "lon": data['coord']['lon'].toString(),
      };
    } else {
      throw Exception("Failed to fetch weather: ${response.body}");
    }
  }

  // Fetch 5-day forecast
  static Future<List<Map<String, String>>> fetch7DayForecast(String city) async {
    final url = Uri.parse(
      "https://api.openweathermap.org/data/2.5/forecast"
          "?q=$city&appid=$apiKey&units=metric",
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      List<Map<String, String>> forecastList = [];

      Map<String, Map<String, dynamic>> dailyData = {};

      for (var item in data['list']) {
        final date = DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000);
        final key = "${date.year}-${date.month}-${date.day}";

        if (date.hour >= 11 && date.hour <= 14 && !dailyData.containsKey(key)) {
          dailyData[key] = {
            'date': date,
            'temp': item['main']['temp'],
            'condition': item['weather'][0]['main'],
            'icon': item['weather'][0]['icon'],
          };
        }
      }

      for (var entry in dailyData.entries.take(5)) {
        final d = entry.value;
        forecastList.add({
          "day": _mapWeekday(d['date'].weekday),
          "temperature": "${d['temp'].toInt()}°C",
          "condition": d['condition'],
          "icon": d['icon'],
        });
      }

      return forecastList;
    } else {
      throw Exception("Failed to fetch forecast: ${response.body}");
    }
  }

  static String _mapWeekday(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }
}
