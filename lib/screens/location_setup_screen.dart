import 'package:flutter/material.dart';
import 'home_screen.dart';

class LocationSetupScreen extends StatefulWidget {
  const LocationSetupScreen({super.key});

  @override
  State<LocationSetupScreen> createState() => _LocationSetupScreenState();
}

class _LocationSetupScreenState extends State<LocationSetupScreen> {
  // 3단계 구조: 대륙 -> 나라 -> 도시 데이터
  final Map<String, Map<String, Map<String, String>>> _regionMap = {
    '아시아 🌏': {
      '대한민국 🇰🇷': {
        '서울특별시': 'Seoul', '부산광역시': 'Busan', '인천광역시': 'Incheon', '대구광역시': 'Daegu',
        '대전광역시': 'Daejeon', '광주광역시': 'Gwangju', '울산광역시': 'Ulsan', '제주특별자치도': 'Jeju',
        '수원시': 'Suwon', '창원시': 'Changwon', '포항시': 'Pohang', '거제시': 'Geoje',
        '전주시': 'Jeonju', '천안시': 'Cheonan', '청주시': 'Cheongju', '구미시': 'Gumi',
        '경주시': 'Gyeongju', '진주시': 'Jinju', '김해시': 'Gimhae', '춘천시': 'Chuncheon',
        '강릉시': 'Gangneung', '원주시': 'Wonju', '목포시': 'Mokpo', '여수시': 'Yeosu',
        '순천시': 'Suncheon', '안동시': 'Andong',
        '직접 입력하기...': 'MANUAL', // 수동 입력 옵션
      },
      '일본 🇯🇵': {'도쿄': 'Tokyo', '오사카': 'Osaka', '후쿠오카': 'Fukuoka', '삿포로': 'Sapporo', '오키나와': 'Okinawa', '직접 입력하기...': 'MANUAL'},
      '중국 🇨🇳': {'베이징': 'Beijing', '상하이': 'Shanghai', '칭다오': 'Qingdao', '직접 입력하기...': 'MANUAL'},
      '베트남 🇻🇳': {'다낭': 'Da Nang', '하노이': 'Hanoi', '호치민': 'Ho Chi Minh City', '직접 입력하기...': 'MANUAL'},
      '태국 🇹🇭': {'방콕': 'Bangkok', '치앙마이': 'Chiang Mai', '푸껫': 'Phuket', '직접 입력하기...': 'MANUAL'},
    },
    '북아메리카 🌎': {
      '미국 🇺🇸': {'뉴욕': 'New York', '로스앤젤레스': 'Los Angeles', '시카고': 'Chicago', '하와이': 'Hawaii', '샌프란시스코': 'San Francisco', '시애틀': 'Seattle', '직접 입력하기...': 'MANUAL'},
      '캐나다 🇨🇦': {'토론토': 'Toronto', '밴쿠버': 'Vancouver', '직접 입력하기...': 'MANUAL'},
    },
    '유럽 🇪🇺': {
      '영국 🇬🇧': {'런던': 'London', '맨체스터': 'Manchester', '에든버러': 'Edinburgh', '직접 입력하기...': 'MANUAL'},
      '프랑스 🇫🇷': {'파리': 'Paris', '마르세유': 'Marseille', '니스': 'Nice', '직접 입력하기...': 'MANUAL'},
      '이탈리아 🇮🇹': {'로마': 'Rome', '밀라노': 'Milan', '베네치아': 'Venice', '직접 입력하기...': 'MANUAL'},
      '독일 🇩🇪': {'베를린': 'Berlin', '뮌헨': 'Munich', '프랑크푸르트': 'Frankfurt', '직접 입력하기...': 'MANUAL'},
    },
    '오세아니아 🦘': {
      '호주 🇦🇺': {'시드니': 'Sydney', '멜버른': 'Melbourne', '브리즈번': 'Brisbane', '직접 입력하기...': 'MANUAL'},
      '뉴질랜드 🇳🇿': {'오클랜드': 'Auckland', '웰링턴': 'Wellington', '직접 입력하기...': 'MANUAL'},
    }
  };

  String? _selectedContinent;
  String? _selectedCountry;
  String? _selectedCityName;
  String? _selectedCityApiName;
  
  final TextEditingController _manualCityController = TextEditingController();

  void _navigateToHome(BuildContext context, String cityName, String displayName) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => HomeScreen(cityName: cityName, displayName: displayName)),
    );
  }

  Widget _buildCityButton(BuildContext context, String displayName, String apiName, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 30),
      child: ElevatedButton.icon(
        onPressed: () => _navigateToHome(context, apiName, displayName),
        icon: Icon(icon, size: 24),
        label: Text(displayName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 1,
        ),
      ),
    );
  }

  void _showOtherRegionDialog() {
    // 다이얼로그 열 때 상태 초기화
    _selectedContinent = null;
    _selectedCountry = null;
    _selectedCityName = null;
    _selectedCityApiName = null;
    _manualCityController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // 키보드가 올라올 때 화면이 밀려 올라가도록 설정
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 25.0, right: 25.0, top: 25.0,
                bottom: MediaQuery.of(context).viewInsets.bottom + 25.0, // 키보드 높이만큼 여백 확보
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('상세 지역 선택', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 25),
                    
                    // 1. 대륙 선택
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: '1. 대륙을 고르세요',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      value: _selectedContinent,
                      items: _regionMap.keys.map((continent) {
                        return DropdownMenuItem(value: continent, child: Text(continent));
                      }).toList(),
                      onChanged: (val) {
                        setModalState(() {
                          _selectedContinent = val;
                          _selectedCountry = null; // 하위 카테고리 초기화
                          _selectedCityName = null;
                          _selectedCityApiName = null;
                        });
                      },
                    ),
                    const SizedBox(height: 15),

                    // 2. 나라 선택
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: '2. 나라를 고르세요',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      value: _selectedCountry,
                      items: _selectedContinent == null
                          ? []
                          : _regionMap[_selectedContinent!]!.keys.map((country) {
                              return DropdownMenuItem(value: country, child: Text(country));
                            }).toList(),
                      onChanged: (val) {
                        setModalState(() {
                          _selectedCountry = val;
                          _selectedCityName = null;
                          _selectedCityApiName = null;
                        });
                      },
                    ),
                    const SizedBox(height: 15),

                    // 3. 지역(도시) 선택
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: '3. 지역(도시)을 고르세요',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      value: _selectedCityName,
                      items: _selectedCountry == null
                          ? []
                          : _regionMap[_selectedContinent!]![_selectedCountry!]!.keys.map((city) {
                              return DropdownMenuItem(value: city, child: Text(city));
                            }).toList(),
                      onChanged: (val) {
                        setModalState(() {
                          _selectedCityName = val;
                          _selectedCityApiName = _regionMap[_selectedContinent!]![_selectedCountry!]![val!];
                        });
                      },
                    ),
                    
                    // 4. 직접 입력 창 (선택 시 등장)
                    if (_selectedCityApiName == 'MANUAL') ...[
                      const SizedBox(height: 15),
                      TextField(
                        controller: _manualCityController,
                        decoration: InputDecoration(
                          labelText: '원하시는 소도시 이름을 한글/영어로 입력하세요',
                          hintText: '예: 밀양, 속초, Los Angeles',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          prefixIcon: const Icon(Icons.edit),
                        ),
                        onChanged: (val) {
                          setModalState(() {}); // 텍스트 칠 때마다 확인 버튼 활성화 여부 업데이트
                        },
                      ),
                    ],

                    const SizedBox(height: 30),

                    // 확인 버튼
                    ElevatedButton(
                      onPressed: (_selectedCityApiName == null || (_selectedCityApiName == 'MANUAL' && _manualCityController.text.trim().isEmpty))
                          ? null
                          : () {
                              Navigator.pop(context); // 시트 닫기
                              if (_selectedCityApiName == 'MANUAL') {
                                // 사용자가 직접 텍스트로 친 도시 검색
                                _navigateToHome(context, _manualCityController.text.trim(), _manualCityController.text.trim());
                              } else {
                                // 미리 정의된 도시 검색 (디스플레이용 이름은 잘라서 짧게)
                                _navigateToHome(context, _selectedCityApiName!, _selectedCityName!.split(' ').first);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        backgroundColor: Colors.blueAccent,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('날씨 확인하기', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.location_on, size: 60, color: Colors.blueAccent),
                const SizedBox(height: 15),
                const Text(
                  '지역을 선택해주세요.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 40),
                _buildCityButton(context, '서울특별시', 'Seoul', Icons.location_city),
                _buildCityButton(context, '인천광역시', 'Incheon', Icons.flight_takeoff),
                _buildCityButton(context, '대전광역시', 'Daejeon', Icons.science),
                _buildCityButton(context, '대구광역시', 'Daegu', Icons.local_fire_department),
                _buildCityButton(context, '부산광역시', 'Busan', Icons.directions_boat),
                _buildCityButton(context, '제주특별자치도', 'Jeju', Icons.landscape),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 30),
                  child: ElevatedButton.icon(
                    onPressed: _showOtherRegionDialog,
                    icon: const Icon(Icons.public, size: 24),
                    label: const Text('다른 지역 상세 검색', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      elevation: 2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
