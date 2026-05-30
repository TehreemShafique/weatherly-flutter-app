String weatherRecommendation(int temp, String condition) {
  final String weather = condition.toLowerCase();

  if (weather.contains('rain') || weather.contains('drizzle')) {
    return "Better to stay indoors today ☔";
  }
  else if (weather.contains('snow')) {
    return "Snowy weather! Stay warm and drive carefully ❄️";
  }
  else if (weather.contains('storm') || weather.contains('thunder')) {
    return "Stormy weather! Avoid going outside ⚡";
  }
  else if (temp > 30) {
    return "Hot weather! Stay hydrated and avoid direct sun 🌞";
  }
  else if (temp < 10) {
    return "Cold weather! Wear warm clothes 🧥";
  }
  else {
    return "Weather is pleasant today! Wear light clothes 🙂";
  }
}
