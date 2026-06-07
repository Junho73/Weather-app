import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherApi {
  static const String apiKey = '7f94353ffe8bb981f3a86ba41c8984ac';
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<Weather> fetchWeather(String cityName) async {
    final weatherUrl = Uri.parse('$baseUrl/weather?q=$cityName&appid=$apiKey&units=metric&lang=kr');
    final weatherRes = await http.get(weatherUrl);

    if (weatherRes.statusCode != 200) {
      throw Exception('도시 날씨를 가져오는데 실패했습니다.');
    }

    final weatherJson = json.decode(weatherRes.body);
    Weather weather = Weather.fromJson(weatherJson);

    // 미세먼지(대기질) 가져오기
    try {
      final aqiUrl = Uri.parse('$baseUrl/air_pollution?lat=${weather.lat}&lon=${weather.lon}&appid=$apiKey');
      final aqiRes = await http.get(aqiUrl);
      if (aqiRes.statusCode == 200) {
        final aqiJson = json.decode(aqiRes.body);
        weather.aqi = aqiJson['list'][0]['main']['aqi'];
      }
    } catch (e) {
      print('미세먼지 로드 실패: $e');
    }

    // 현재 강수 확률 가져오기 위해 예보를 살짝 찔러봅니다.
    try {
      final forecast = await fetchForecast(cityName);
      if (forecast.isNotEmpty) {
        weather.pop = forecast.first.pop;
      }
    } catch (e) {
      print('강수확률 로드 실패: $e');
    }

    return weather;
  }

  Future<List<Forecast>> fetchForecast(String cityName) async {
    final url = Uri.parse('$baseUrl/forecast?q=$cityName&appid=$apiKey&units=metric&lang=kr');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      final List list = jsonResponse['list'];
      return list.map((item) => Forecast.fromJson(item)).toList();
    } else {
      throw Exception('예보를 가져오는데 실패했습니다.');
    }
  }
}
