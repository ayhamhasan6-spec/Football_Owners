import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart'; // for debugPrint

class WeatherService {
  static const _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  static Future<Map<String, dynamic>?> fetchWeather({
    required double lat,
    required double lon,
  }) async {
    try {
      debugPrint('🌤️ Weather Request: lat=$lat, lon=$lon');

      // Validate coordinates
      if (lat == 0.0 || lon == 0.0) {
        debugPrint('❌ Invalid coordinates (0,0)');
        return null;
      }

      final url = Uri.parse(
        '$_baseUrl'
        '?latitude=$lat'
        '&longitude=$lon'
        '&current=temperature_2m,relative_humidity_2m,precipitation,weather_code,wind_speed_10m'
        '&timezone=auto',
      );

      debugPrint('🔗 URL: $url');

      final response = await http.get(url).timeout(const Duration(seconds: 10));

      debugPrint('📡 Status Code: ${response.statusCode}');

      if (response.statusCode != 200) {
        debugPrint('❌ HTTP Error: ${response.body}');
        return null;
      }

      final data = json.decode(response.body);
      debugPrint(
        '📦 Response: ${jsonEncode(data).substring(0, min(200, jsonEncode(data).length))}...',
      );

      if (data['current'] == null) {
        debugPrint('❌ No "current" field in response');
        return null;
      }

      final result = {
        'temperature': data['current']['temperature_2m']?.toDouble(),
        'humidity': data['current']['relative_humidity_2m']?.toInt(),
        'precipitation': data['current']['precipitation']?.toDouble() ?? 0.0,
        'windSpeed': data['current']['wind_speed_10m']?.toDouble(),
        'weatherCode': data['current']['weather_code']?.toInt(),
        'icon': _getWeatherIcon(data['current']['weather_code']),
        'label': _getWeatherLabel(data['current']['weather_code']),
      };

      debugPrint('✅ Parsed Weather: $result');
      return result;
    } catch (e, stack) {
      debugPrint('💥 Exception: $e');
      debugPrint('📋 Stack: $stack');
      return null;
    }
  }

  // Helper to avoid substring error on short strings
  static int min(int a, int b) => a < b ? a : b;

  static String _getWeatherIcon(int? code) {
    switch (code) {
      case 0:
        return '☀️';
      case 1:
      case 2:
      case 3:
        return '🌤️';
      case 45:
      case 48:
        return '🌫️';
      case 51:
      case 53:
      case 55:
        return '🌦️';
      case 61:
      case 63:
      case 65:
        return '🌧️';
      case 71:
      case 73:
      case 75:
        return '🌨️';
      case 80:
      case 81:
      case 82:
        return '🌦️';
      case 95:
      case 96:
      case 99:
        return '⛈️';
      default:
        return '🌡️';
    }
  }

  static String _getWeatherLabel(int? code) {
    switch (code) {
      case 0:
        return 'weather_clear';
      case 1:
      case 2:
      case 3:
        return 'weather_cloudy';
      case 45:
      case 48:
        return 'weather_fog';
      case 51:
      case 53:
      case 55:
        return 'weather_drizzle';
      case 61:
      case 63:
      case 65:
        return 'weather_rain';
      case 71:
      case 73:
      case 75:
        return 'weather_snow';
      case 80:
      case 81:
      case 82:
        return 'weather_rain';
      case 95:
      case 96:
      case 99:
        return 'weather_storm';
      default:
        return 'weather_unknown';
    }
  }
}
