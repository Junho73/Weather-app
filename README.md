# 🌤️ Flutter Weather App V2

Flutter로 개발된 직관적이고 감각적인 날씨 정보 애플리케이션입니다.
전 세계의 날씨 정보뿐만 아니라, 미세먼지 농도와 5일간의 상세 예보를 제공합니다.

## ✨ 주요 기능 (Features)
- **4사분면 랜딩 페이지**: 앱 시작 시 해, 구름, 비, 눈 아이콘이 표시되는 감각적인 스플래시 화면.
- **다단계 지역 선택**: `대륙 -> 나라 -> 도시`의 3단계 선택을 통한 쉽고 빠른 지역 설정.
- **국내 소도시 완벽 지원**: '직접 입력하기'를 통해 전 세계 소도시(예: 창원, 거제 등) 검색 가능.
- **상세 날씨 정보**: 현재 기온, 습도, 풍속 외에 **미세먼지(AQI) 농도** 및 **오늘의 강수 확률** 제공.
- **5일 예보 지원**: 시간대별(3시간 간격) 날씨 예보와 더불어, 날짜별 5일 주간 예보 제공.

## 🛠️ 기술 스택 및 환경 (Tech Stack)
- **언어 (Language)**: Dart
- **프레임워크 (Framework)**: Flutter
- **주요 패키지**: 
  - `http`: REST API 통신
  - `intl`: 시간/날짜 포맷팅 및 한국어 로컬라이제이션

## 📡 사용된 API (API Used)
**[OpenWeatherMap API](https://openweathermap.org/)**
- **Current Weather API** (`/data/2.5/weather`): 실시간 기온, 습도, 풍속, 위경도 좌표 조회.
- **5 Day / 3 Hour Forecast API** (`/data/2.5/forecast`): 5일간의 3시간 간격 예보 및 강수 확률(POP) 데이터.
- **Air Pollution API** (`/data/2.5/air_pollution`): Current Weather에서 얻은 위경도(Lat/Lon)를 바탕으로 현재 대기질(미세먼지) 지수 조회.

## 📂 프로젝트 구조 및 주요 함수 설명

```text
lib/
├── main.dart                   # 앱의 진입점 및 테마, 초기화 로직
├── models/
│   └── weather_model.dart      # JSON 데이터를 Dart 객체로 변환하는 모델 클래스
├── screens/
│   ├── splash_screen.dart      # 4사분면 UI 기반의 초기 랜딩 페이지
│   ├── location_setup_screen.dart # 3단계 Dropdown 및 검색 UI가 있는 지역 설정 화면
│   └── home_screen.dart        # 현재 날씨, 상세 지표, 5일 예보를 렌더링하는 메인 화면
└── services/
    └── weather_api.dart        # OpenWeatherMap API 호출 로직 분리
```

### 🔹 주요 함수 로직
* **`WeatherApi.fetchWeather(String cityName)`**: 
  * 입력된 도시 이름으로 현재 날씨 API를 호출합니다.
  * 응답받은 좌표(`lat`, `lon`)를 재활용하여 대기질 API를 추가 호출하고, 동시에 예보 API를 호출하여 오늘 강수 확률을 하나로 묶어 반환합니다.
* **`_buildDailyForecastList()`** (in `home_screen.dart`): 
  * 3시간 간격의 예보 리스트를 순회하며, 매일 **낮 12시 데이터**를 해당 날짜의 대표 날씨로 그룹화하여 일별 예보 UI로 가공합니다.
* **`_showOtherRegionDialog()`** (in `location_setup_screen.dart`): 
  * BottomSheet 내에서 대륙 -> 국가 -> 도시의 계층적 Dropdown 상태(`StatefulBuilder` 사용)를 관리하며, '직접 입력' 시 TextField를 동적으로 렌더링합니다.

## 🚀 실행 방법 (How to Run)
1. Repository 클론
   ```bash
   git clone https://github.com/Junho73/Weather-app.git
   ```
2. 패키지 다운로드
   ```bash
   flutter pub get
   ```
3. 앱 실행
   ```bash
   flutter run
   ```
