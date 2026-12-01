import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';
import '../models/forecast.dart';

class WeatherService {
  static const String _apiKey = String.fromEnvironment('OPENWEATHER_API_KEY');

  void _requireKey() {
    if (_apiKey.trim().isEmpty) {
      throw Exception('OpenWeatherMap API key is not configured.');
    }
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      return await http.get(uri).timeout(const Duration(seconds: 15));
    } catch (_) {
      // Do not surface request URLs, which contain the API key.
      throw Exception('Weather service unavailable.');
    }
  }

  Future<Weather> fetchWeather(String city, String lang) async {
    _requireKey();
    final query = Uri.encodeComponent(city);
    final uri = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?q=$query&appid=$_apiKey&units=metric&lang=$lang',
    );
    final response = await _get(uri);
    if (response.statusCode == 200) {
      return Weather.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Error ${response.statusCode}');
    }
  }

  Future<List<Forecast>> fetchForecast(String city, String lang) async {
    _requireKey();
    final query = Uri.encodeComponent(city);
    final geoUri = Uri.parse(
      'https://api.openweathermap.org/geo/1.0/direct?q=$query&limit=1&appid=$_apiKey',
    );
    final geoRes = await _get(geoUri);
    if (geoRes.statusCode != 200) {
      throw Exception('Geocoding error ${geoRes.statusCode}');
    }
    final locations = jsonDecode(geoRes.body) as List;
    if (locations.isEmpty) throw Exception('City not found.');
    final geoJson = locations.first;
    final lat = geoJson['lat'], lon = geoJson['lon'];

    final uri = Uri.parse(
      'https://api.openweathermap.org/data/2.5/onecall?'
          'lat=$lat&lon=$lon&exclude=current,minutely,hourly,alerts'
          '&units=metric&lang=$lang&appid=$_apiKey',
    );
    final res = await _get(uri);

    if (res.statusCode != 200) {
      throw Exception('Forecast error ${res.statusCode}');
    }
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;

    final List<dynamic>? dailyData = decoded['daily'] as List<dynamic>?;

    if (dailyData == null) {
      return [];
    }

    final slice = dailyData.length >= 6 ? dailyData.sublist(1, 6) : dailyData;
    return slice
        .map((e) => Forecast.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}