import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class WeatherInfo {
  final double tempC;
  final String description;
  WeatherInfo({required this.tempC, required this.description});
}

class WeatherService {
  final String apiKey;
  WeatherService({required this.apiKey});

  Future<WeatherInfo> fetchWeather() async {
    final Position pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.low,
    );

    final Uri url = Uri.parse(
      'http://api.weatherapi.com/v1/current.json'
      '?key=$apiKey&q=${pos.latitude},${pos.longitude}&aqi=no',
    );

    final response = await http.get(url);
    if (response.statusCode != 200) {
      throw Exception('Błąd pobierania pogody');
    }

    final Map<String, Object?> data =
        jsonDecode(response.body) as Map<String, Object?>;
    final Map<String, Object?> current =
        data['current'] as Map<String, Object?>;

    final double tempC = (current['temp_c'] as num).toDouble();
    final Map<String, Object?> condition =
        current['condition'] as Map<String, Object?>;
    final String text = condition['text'] as String;

    return WeatherInfo(tempC: tempC, description: text);
  }
}
