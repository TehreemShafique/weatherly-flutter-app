import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;

class UnsplashApi {
  static const String accessKey = "B5aLqGJBfRS-_Q-XqDlYm_fP0nR_O7nUwaOQo0A0DEg";
  static const String corsProxy = "https://api.allorigins.win/raw?url=";

  /// Get city image based on time of day (day/night)
  static Future<String?> getCityImage(String cityName, bool isNightTime) async {
    try {
      final timeQuery = isNightTime ? "night" : "day";
      final apiUrl = "https://api.unsplash.com/search/photos?query=$cityName+city+skyline+$timeQuery&client_id=$accessKey&per_page=1&orientation=portrait";

      final url = kIsWeb
          ? Uri.parse("$corsProxy${Uri.encodeComponent(apiUrl)}")
          : Uri.parse(apiUrl);

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['results'] != null && data['results'].isNotEmpty) {
          return data['results'][0]['urls']['regular'];
        }
      }
      return null;
    } catch (e) {
      print("Error fetching city image: $e");
      return null;
    }
  }
}