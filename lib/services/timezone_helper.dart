class TimezoneHelper {
  /// Get local time for a city based on latitude and longitude
  /// This calculates approximate local time using UTC offset
  static DateTime getLocalTime(double lat, double lon) {
    // Calculate approximate timezone offset based on longitude
    // Longitude ranges from -180 to 180, and Earth has 24 timezones
    final timezoneOffsetHours = (lon / 15).round();

    final utcNow = DateTime.now().toUtc();
    final localTime = utcNow.add(Duration(hours: timezoneOffsetHours));

    return localTime;
  }

  /// Check if it's nighttime (between 6 PM and 6 AM)
  static bool isNightTime(DateTime localTime) {
    final hour = localTime.hour;
    return hour >= 18 || hour < 6;
  }

  /// Format time as HH:MM AM/PM
  static String formatTime(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  /// Get time period label
  static String getTimePeriod(DateTime localTime) {
    final hour = localTime.hour;

    if (hour >= 5 && hour < 12) {
      return '🌅 Morning';
    } else if (hour >= 12 && hour < 17) {
      return '☀️ Afternoon';
    } else if (hour >= 17 && hour < 20) {
      return '🌆 Evening';
    } else {
      return '🌙 Night';
    }
  }
}