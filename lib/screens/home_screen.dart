import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/weather_model.dart';
import '../services/weather_api.dart';
import 'location_setup_screen.dart';

class HomeScreen extends StatefulWidget {
  final String cityName;
  final String displayName;
  const HomeScreen({super.key, required this.cityName, required this.displayName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherApi _weatherApi = WeatherApi();
  Weather? _weather;
  List<Forecast>? _forecastList;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() { _isLoading = true; _errorMessage = null; });
    try {
      final weather = await _weatherApi.fetchWeather(widget.cityName);
      final forecast = await _weatherApi.fetchForecast(widget.cityName);
      setState(() {
        _weather = weather;
        _forecastList = forecast;
      });
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(widget.displayName, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w900, fontSize: 24)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.location_on, color: Colors.blueAccent, size: 28),
            onPressed: () {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LocationSetupScreen()));
            },
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)))
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildCurrentWeather(),
                          const SizedBox(height: 20),
                          _buildExtraDetails(),
                          const SizedBox(height: 40),
                          
                          // 시간대별 예보
                          const Text('시간대별 예보', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 15),
                          _buildHourlyForecastList(),
                          
                          const SizedBox(height: 40),

                          // 일별 5일 예보
                          const Text('일별 5일 예보', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 15),
                          _buildDailyForecastList(),
                          
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  Widget _buildCurrentWeather() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Image.network('https://openweathermap.org/img/wn/${_weather!.icon}@4x.png', width: 140, height: 140),
          Text('${_weather!.temperature.toStringAsFixed(1)}°', style: const TextStyle(fontSize: 70, fontWeight: FontWeight.w900)),
          Text(_weather!.description, style: const TextStyle(fontSize: 22, color: Colors.blueGrey, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildExtraDetails() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildDetailCard('습도', '${_weather!.humidity}%', Icons.water_drop, Colors.blue),
        _buildDetailCard('풍속', '${_weather!.windSpeed}m/s', Icons.air, Colors.grey),
        _buildDetailCard('미세먼지', _weather!.aqiString, Icons.eco, Colors.green),
        _buildDetailCard('강수확률', '${(_weather!.pop * 100).toInt()}%', Icons.umbrella, Colors.indigo),
      ],
    );
  }

  Widget _buildDetailCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 5),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600)),
            const SizedBox(height: 5),
            Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  // 1. 기존의 가로 스크롤 (시간대별)
  Widget _buildHourlyForecastList() {
    return SizedBox(
      height: 150,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _forecastList!.length > 12 ? 12 : _forecastList!.length, // 하루치 정도만 보여줌
        itemBuilder: (context, index) {
          final forecast = _forecastList![index];
          final timeFormat = DateFormat('MM/dd\nHH:mm').format(forecast.dateTime);
          
          return Container(
            width: 80,
            margin: const EdgeInsets.only(right: 15),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(timeFormat, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.blueGrey, fontWeight: FontWeight.w600)),
                Image.network('https://openweathermap.org/img/wn/${forecast.icon}.png', width: 50, height: 50),
                Text('${forecast.temperature.toStringAsFixed(1)}°', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                Text('${(forecast.pop * 100).toInt()}%', style: const TextStyle(fontSize: 12, color: Colors.indigo, fontWeight: FontWeight.bold)),
              ],
            ),
          );
        },
      ),
    );
  }

  // 2. 새로 추가되는 세로 리스트 (일별 5일 예보)
  Widget _buildDailyForecastList() {
    if (_forecastList == null) return const SizedBox();

    // 일별 데이터 추출 로직 (매일 낮 12시 혹은 첫 데이터 기준)
    Map<String, Forecast> dailyMap = {};
    for (var f in _forecastList!) {
      String dateKey = DateFormat('yyyy-MM-dd').format(f.dateTime);
      // 아직 해당 날짜가 없거나, 낮 12시 데이터면 덮어쓰기
      if (!dailyMap.containsKey(dateKey) || f.dateTime.hour == 12) {
        dailyMap[dateKey] = f;
      }
    }

    List<Forecast> dailyList = dailyMap.values.toList();
    if (dailyList.length > 5) dailyList = dailyList.sublist(0, 5);

    return Column(
      children: dailyList.map((forecast) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 날짜 (예: 06/07 (금))
              SizedBox(
                width: 90,
                child: Text(DateFormat('MM/dd (E)', 'ko_KR').format(forecast.dateTime), 
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              // 아이콘 + 온도
              Row(
                children: [
                  Image.network('https://openweathermap.org/img/wn/${forecast.icon}.png', width: 40, height: 40),
                  const SizedBox(width: 10),
                  Text('${forecast.temperature.toStringAsFixed(1)}°', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                ],
              ),
              // 강수확률
              SizedBox(
                width: 50,
                child: Text('☂ ${(forecast.pop * 100).toInt()}%', textAlign: TextAlign.right, style: const TextStyle(fontSize: 14, color: Colors.indigo, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
