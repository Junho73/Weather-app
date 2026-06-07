class Weather {
  final String cityName;
  final double temperature;
  final String description;
  final String icon;
  final double lat;
  final double lon;
  
  final int humidity; // 습도
  final double windSpeed; // 풍속
  int aqi; // 대기질 지수 (1: 좋음, 2: 보통, 3: 민감군나쁨, 4: 나쁨, 5: 매우나쁨)
  double pop; // 강수 확률 (0.0 ~ 1.0)

  Weather({
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.icon,
    required this.lat,
    required this.lon,
    required this.humidity,
    required this.windSpeed,
    this.aqi = 0,
    this.pop = 0.0,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['name'],
      temperature: json['main']['temp'].toDouble(),
      description: json['weather'][0]['description'],
      icon: json['weather'][0]['icon'],
      lat: json['coord']['lat'].toDouble(),
      lon: json['coord']['lon'].toDouble(),
      humidity: json['main']['humidity'],
      windSpeed: json['wind']['speed'].toDouble(),
    );
  }

  // 대기질을 한국어로 변환하는 헬퍼 메서드
  String get aqiString {
    switch (aqi) {
      case 1: return '좋음 🟢';
      case 2: return '보통 🟡';
      case 3: return '민감군 나쁨 🟠';
      case 4: return '나쁨 🔴';
      case 5: return '매우 나쁨 🟤';
      default: return '정보 없음';
    }
  }
}

class Forecast {
  final DateTime dateTime;
  final double temperature;
  final String icon;
  final double pop;

  Forecast({
    required this.dateTime,
    required this.temperature,
    required this.icon,
    required this.pop,
  });

  factory Forecast.fromJson(Map<String, dynamic> json) {
    return Forecast(
      dateTime: DateTime.parse(json['dt_txt']),
      temperature: json['main']['temp'].toDouble(),
      icon: json['weather'][0]['icon'],
      pop: json['pop'].toDouble(),
    );
  }
}
