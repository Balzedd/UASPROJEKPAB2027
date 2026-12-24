import 'dart:math' as math;
import 'dart:ui';

import 'package:projekuas_skycast/location_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:projekuas_skycast/models/city.dart';
import 'package:projekuas_skycast/models/weather_data.dart';
import 'package:projekuas_skycast/models/weather_theme.dart';
import 'package:projekuas_skycast/ui/animations.dart';
import 'package:projekuas_skycast/ui/cities_page.dart';
import 'package:projekuas_skycast/ui/city_clock.dart';
import 'package:projekuas_skycast/ui/city_search.dart';
import 'package:projekuas_skycast/ui/get_started.dart';
import 'package:projekuas_skycast/ui/weather_effect.dart';
import 'package:projekuas_skycast/ui/weather_icon.dart';
import 'package:projekuas_skycast/weather_service.dart';
import 'package:projekuas_skycast/models/city_storage.dart';

double _clamp01(double value) => math.max(0.0, math.min(1.0, value));

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final WeatherService _service = WeatherService();

  // Seberapa jauh panel bawah ditarik ke atas: 0 (tertutup) sampai 1 (penuh)
  final ValueNotifier<double> _sheetProgress = ValueNotifier<double>(0);

  City selectedCity = City.defaultCity;
  WeatherData? data;

  bool loading = true;
  String errorMessage = '';

  // 0 = prakiraan per jam, 1 = prakiraan mingguan
  int tab = 0;
  int selectedHourly = 0;
  int selectedDaily = 0;
  bool usingGps = false;
  bool locating = false;

  static const Color _selectedPill = Color(0xFF14606F);

  @override
  void initState() {
    super.initState();
    fetchWeatherData();
  }

  @override
  void dispose() {
    _sheetProgress.dispose();
    super.dispose();
  }

  // Mengambil data cuaca kota yang dipilih
  Future<void> fetchWeatherData() async {
    setState(() {
      loading = true;
      errorMessage = '';
    });

    final city = selectedCity;

    try {
      final results = await Future.wait<Map<String, dynamic>?>([
        _service.getCurrent(city),
        _service.getForecast(city),
        _service.getAirQuality(city),
      ]);

      final weather =
          WeatherData.fromJson(results[0]!, results[1]!, results[2]);

      // Abaikan jika pengguna sudah pindah ke kota lain
      if (!mounted || !identical(city, selectedCity)) return;

      _sheetProgress.value = 0;

      setState(() {
        data = weather;
        selectedHourly = 0;
        selectedDaily = 0;
        loading = false;
        errorMessage = '';
      });
    } catch (e) {
      if (!mounted || !identical(city, selectedCity)) return;

      setState(() {
        loading = false;
        errorMessage = e is WeatherException
            ? e.message
            : 'Terjadi kesalahan saat memuat data. Coba lagi.';
      });
    }
  }

  // Membuka daftar kota lain; kota yang diketuk menjadi kota yang tampil
  Future<void> openCities() async {
    final picked = await Navigator.push<City>(
      context,
      riseRoute<City>(CitiesPage(current: selectedCity)),
    );

    if (picked == null || !mounted) return;

    if (!identical(picked, selectedCity)) {
      setState(() {
        selectedCity = picked;
      });

      fetchWeatherData();
    }
  }

  // Mencari kota di seluruh dunia lalu menampilkannya
  Future<void> searchCity() async {
    final picked = await showCitySearch(context);

    if (picked == null || !mounted) return;

    final city = City.register(picked);
    city.isSelected = true;
        CityStorage.save();          // <- tambahkan


    setState(() {
      selectedCity = city;
      
    });

    fetchWeatherData();
  }

  // Kembali ke kota bawaan
  // Kembali ke halaman awal (Get started)
  void backToStart() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        appRoute(const GetStarted()),
      );
    }
  }

  void goToDefaultCity() {
    if (identical(selectedCity, City.defaultCity)) return;

    setState(() {
      selectedCity = City.defaultCity;
      usingGps = false;
    });

    fetchWeatherData();
  }
    // Pesan singkat di bagian bawah layar
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 110),
      ),
    );
  }

  // Cuaca di lokasi HP sekarang (GPS)
  Future<void> goToMyLocation() async {
    if (locating) return;

    setState(() {
      locating = true;
    });

    try {
      final position = await LocationService.currentPosition();

      final city = await _service.cityFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (!mounted) return;

      setState(() {
        selectedCity = city;
        usingGps = true;
        locating = false;
      });

      fetchWeatherData();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        locating = false;
      });

      _showMessage(
        e is WeatherException
            ? e.message
            : 'Gagal mengambil lokasi. Coba lagi.',
      );
    }
  }

  // Titik prakiraan yang sedang dipilih (menentukan isi bagian atas)
  ForecastPoint _activePoint(WeatherData d) {
    if (tab == 1 && d.daily.isNotEmpty) {
      return d.daily[math.min(selectedDaily, d.daily.length - 1)];
    }

    return d.hourly[math.min(selectedHourly, d.hourly.length - 1)];
  }

  String _hiLo(WeatherData d) {
    if (tab == 1 && d.daily.isNotEmpty) {
      final point = _activePoint(d);

      final max = (point.tempMax ?? point.temp).round();
      final min = (point.tempMin ?? point.temp).round();

      return '${point.label} $max°/$min°';
    }

    return '${d.dayLabel} ${d.maxTemp.round()}°/${d.minTemp.round()}°';
  }

  @override
  Widget build(BuildContext context) {
    final d = data;
    final active = d == null ? null : _activePoint(d);
    final icon = active?.icon ?? '01d';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: AnimatedContainer(
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: skyColors(icon),
            ),
          ),
              child: Stack(
                children: [
                  Positioned.fill(child: WeatherEffect(icon: icon)),    

                  SafeArea(                                             
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 450),
                  child: loading
                      ? const Center(
                          key: ValueKey('loading'),
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : (errorMessage.isNotEmpty || d == null || active == null)
                          ? _errorView()
                          : KeyedSubtree(
                              key: ValueKey(
                                'content-${selectedCity.city}-${selectedCity.lat}',
                              ),
                              child: _content(d, active),
                            ),

                    ),
                  ),                                                  

                  SafeArea(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 6, top: 4),
                        child: IconButton(
                          tooltip: 'Kembali ke halaman awal',
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: backToStart,
                        ),
                      ),
                    ),
                  ),                                                     // sampai di sini (baris 235)
                ],                                                       // baris 236
              ),
        ),
      ),
    );
  }

  Widget _errorView() {
    return Center(
      key: const ValueKey('error'),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, color: Colors.white, size: 56),
            const SizedBox(height: 16),
            Text(
              errorMessage.isEmpty
                  ? 'Data cuaca tidak tersedia.'
                  : errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 20),
            Pressable(
              onTap: fetchWeatherData,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Text(
                  'Coba Lagi',
                  style: TextStyle(
                    color: Color(0xFF1F7F95),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: searchCity,
              child: const Text(
                'Cari kota lain',
                style: TextStyle(color: Colors.white),
              ),
            ),
            if (!identical(selectedCity, City.defaultCity))
              TextButton(
                onPressed: goToDefaultCity,
                child: Text(
                  'Kembali ke ${City.defaultCity.city}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Isi utama: bagian atas, ikon besar, panel bawah, dan menu bawah
  // ---------------------------------------------------------------------
  Widget _content(WeatherData d, ForecastPoint active) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;

        return Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _header(d, active),
            ),

            // Ikon cuaca besar, memudar saat panel ditarik naik
            Positioned(
              top: height * 0.30,
              left: 0,
              right: 0,
              height: height * 0.25,
              child: AnimatedBuilder(
                animation: _sheetProgress,
                builder: (context, child) {
                  final progress = _sheetProgress.value;

                  return Opacity(
                    opacity: 1 - progress,
                    child: Transform.scale(
                      scale: 1 - 0.25 * progress,
                      child: child,
                    ),
                  );
                },
                child: Center(
                  child: Floating(
                    distance: 8,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 450),
                      child: WeatherIcon3D(
                        key: ValueKey(active.icon),
                        icon: active.icon,
                        size: height * 0.25,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            _sheet(d),

            Positioned(left: 0, right: 0, bottom: 0, child: _bottomBar()),

            // Tombol muat ulang
            Positioned(
              top: 4,
              right: 6,
              child: IconButton(
                tooltip: 'Muat ulang',
                icon: const Icon(Icons.refresh, color: Colors.white),
                onPressed: fetchWeatherData,
              ),
            ),
          ],
        );
      },
    );
  }

  static const List<Shadow> _textShadow = [
    Shadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 2)),
  ];

  Widget _header(WeatherData d, ForecastPoint active) {
    return AnimatedBuilder(
      animation: _sheetProgress,
      builder: (context, _) {
        final progress = _sheetProgress.value;

        return Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Column(
            children: [
              FadeSlideIn(
                child: Text(
                  selectedCity.city,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    shadows: _textShadow,
                  ),
                ),
              ),

              const SizedBox(height: 4),

              // Jam real time menurut zona waktu kota
              FadeSlideIn(
                index: 1,
                child: CityClock(
                  timezoneOffset: d.timezoneOffset,
                  fontSize: 15,
                  inline: true,
                ),
              ),

              const SizedBox(height: 6),

              SizedBox(
                height: 150,
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    // Tampilan besar (saat panel tertutup)
                    Opacity(
                      opacity: 1 - progress,
                      child: Transform.translate(
                        offset: Offset(0, -24 * progress),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FadeSlideIn(
                              index: 2,
                              child: CountUp(
                                key: ValueKey(
                                    'temp-${active.label}-${active.icon}'),
                                value: active.temp,
                                builder: (context, current) {
                                  return Text(
                                    '${current.round()}°C',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 72,
                                      fontWeight: FontWeight.w300,
                                      height: 1.1,
                                      shadows: _textShadow,
                                    ),
                                  );
                                },
                              ),
                            ),
                            FadeSlideIn(
                              index: 3,
                              child: Text(
                                capitalize(active.description),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w500,
                                  shadows: _textShadow,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _hiLo(d),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Tampilan ringkas (saat panel ditarik penuh)
                    Opacity(
                      opacity: progress,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '${active.temp.round()}°C  |  ${capitalize(active.description)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                            shadows: _textShadow,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------
  // Panel bawah (bisa ditarik): prakiraan, kualitas udara, detail, matahari
  // ---------------------------------------------------------------------
  Widget _sheet(WeatherData d) {
    // Positioned.fill memberi ukuran penuh pada panel, supaya bagian lain
    // di Stack tidak ikut menyusut
    return Positioned.fill(
      child: NotificationListener<DraggableScrollableNotification>(
        onNotification: (notification) {
          final range = notification.maxExtent - notification.minExtent;

          _sheetProgress.value = range <= 0
              ? 0
              : _clamp01(
                  (notification.extent - notification.minExtent) / range);

          return false;
        },
        child: DraggableScrollableSheet(
          initialChildSize: 0.45,
          minChildSize: 0.45,
          maxChildSize: 0.88,
          snap: true,
          builder: (context, controller) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withOpacity(0.22),
                    Colors.white.withOpacity(0.10),
                  ],
                ),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(32)),
                border: Border.all(color: Colors.white.withOpacity(0.35)),
              ),
              child: SingleChildScrollView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _tabButton('Hourly Forecast', 0),
                        _tabButton('Weekly Forecast', 1),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 150,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _pillList(
                          key: ValueKey('pills-$tab'),
                          points: tab == 0 ? d.hourly : d.daily,
                          selected: tab == 0 ? selectedHourly : selectedDaily,
                          onSelect: (index) {
                            setState(() {
                              if (tab == 0) {
                                selectedHourly = index;
                              } else {
                                selectedDaily = index;
                              }
                            });
                          },
                        ),
                      ),
                    ),
                    if (d.aqi != null) ...[
                      const SizedBox(height: 18),
                      _airQualityCard(d),
                    ],
                    const SizedBox(height: 20),
                    const Text(
                      'Weather Details',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _detailsGrid(d),
                    const SizedBox(height: 16),
                    _sunCard(d),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _tabButton(String label, int index) {
    final isActive = tab == index;

    return Pressable(
      haptic: false,
      onTap: () {
        if (tab != index) {
          setState(() {
            tab = index;
          });
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Column(
          children: [
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                color: isActive ? Colors.white : Colors.white60,
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
              child: Text(label),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              height: 3,
              width: isActive ? 44 : 0,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Deretan "pil" prakiraan yang bisa digeser ke samping
  Widget _pillList({
    required Key key,
    required List<ForecastPoint> points,
    required int selected,
    required ValueChanged<int> onSelect,
  }) {
    return ListView.builder(
      key: key,
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      itemCount: points.length,
      itemBuilder: (context, index) {
        final point = points[index];
        final isSelected = index == selected;

        return FadeSlideIn(
          index: index,
          offset: const Offset(0.3, 0),
          child: Pressable(
            onTap: () => onSelect(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              width: 62,
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color:
                    isSelected ? _selectedPill : Colors.white.withOpacity(0.14),
                borderRadius: BorderRadius.circular(34),
                border: Border.all(color: Colors.white.withOpacity(0.35)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isSelected ? 0.25 : 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    point.label,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  WeatherIcon3D(icon: point.icon, size: 34),
                  SizedBox(
                    height: 14,
                    child: point.rainChance >= 10
                        ? Text(
                            '${point.rainChance}%',
                            style: const TextStyle(
                              color: Color(0xFF9ED8FF),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        : null,
                  ),
                  Text(
                    '${point.temp.round()}°C',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  BoxDecoration _glass({double radius = 20}) {
    return BoxDecoration(
      color: Colors.white.withOpacity(0.14),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white.withOpacity(0.30)),
    );
  }

  Widget _airQualityCard(WeatherData d) {
    final aqi = d.aqi ?? 1;

    // Penanda bergeser mengikuti seberapa jauh panel ditarik
    return AnimatedBuilder(
      animation: _sheetProgress,
      builder: (context, _) {
        final position = (aqi - 0.5) / 5 * _clamp01(_sheetProgress.value * 1.6);

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: _glass(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.air, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    'Air Quality',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                d.pm25 == null
                    ? '$aqi - ${aqiLabel(aqi)}'
                    : '$aqi - ${aqiLabel(aqi)}  (PM2.5 ${d.pm25!.toStringAsFixed(1)} µg/m³)',
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;

                  return SizedBox(
                    height: 14,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 4,
                          child: Container(
                            height: 6,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(3),
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF4CD964),
                                  Color(0xFFFFE14D),
                                  Color(0xFFFF9F43),
                                  Color(0xFFFF5E57),
                                  Color(0xFF8E5CF6),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: position * width - 7,
                          top: 0,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.25),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _detailTile(
    IconData icon,
    String label,
    String value, {
    String? sub,
  }) {
    const valueStyle = TextStyle(
      color: Colors.white,
      fontSize: 15,
      fontWeight: FontWeight.w700,
    );

    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: _glass(radius: 18),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: valueStyle),
            ),
            SizedBox(
              height: 14,
              child: sub == null
                  ? null
                  : Text(
                      sub,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 11),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailsGrid(WeatherData d) {
    return Column(
      children: [
        Row(
          children: [
            _detailTile(
              Icons.thermostat,
              'Feels like',
              '${d.feelsLike.round()}°C',
            ),
            _detailTile(
              Icons.air,
              '${windDirection(d.windDeg)} Wind',
              windDescription(d.windMs),
              sub: '${d.windKmh.round()} km/h',
            ),
            _detailTile(
              Icons.water_drop_outlined,
              'Humidity',
              '${d.humidity}%',
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _detailTile(Icons.cloud_outlined, 'Cloudiness', '${d.clouds}%'),
            _detailTile(Icons.speed, 'Air Pressure', '${d.pressure} hPa'),
            _detailTile(
              Icons.visibility_outlined,
              'Visibility',
              '${d.visibilityKm.toStringAsFixed(d.visibilityKm >= 10 ? 0 : 1)} km',
            ),
          ],
        ),
      ],
    );
  }

  // Jam setempat dari waktu UTC (detik) dan selisih zona waktu
  String _clockText(int unixSeconds, int offsetSeconds) {
    final local = DateTime.fromMillisecondsSinceEpoch(
      (unixSeconds + offsetSeconds) * 1000,
      isUtc: true,
    );

    return DateFormat('HH:mm').format(local);
  }

  Widget _sunCard(WeatherData d) {
    final nowSeconds = DateTime.now().millisecondsSinceEpoch / 1000;
    final span = (d.sunset - d.sunrise).toDouble();

    // 0 saat matahari terbit, 1 saat terbenam; di luar itu berarti malam
    final fraction = span <= 0 ? 0.0 : (nowSeconds - d.sunrise) / span;
    final isNight = fraction < 0 || fraction > 1;

    return Container(
      width: double.infinity,
      height: 140,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: _glass(),
      child: Stack(
        children: [
          // Matahari bergerak mengikuti panel yang ditarik
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _sheetProgress,
              builder: (context, _) {
                final reveal = _clamp01((_sheetProgress.value - 0.4) / 0.6);

                return CustomPaint(
                  painter: _SunArcPainter(
                    progress: _clamp01(fraction) * reveal,
                    isNight: isNight,
                  ),
                );
              },
            ),
          ),
          Positioned(
            left: 0,
            bottom: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sunrise',
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
                Text(
                  _clockText(d.sunrise, d.timezoneOffset),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'Sunset',
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
                Text(
                  _clockText(d.sunset, d.timezoneOffset),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Menu bawah melengkung dengan tombol + di tengah
  // ---------------------------------------------------------------------
  Widget _bottomBar() {
    return SizedBox(
      height: 92,
      child: Stack(
        children: [
          // Kaca: isi di belakang menu dibuat buram, lalu dilapisi warna tipis
          Positioned.fill(
            child: ClipPath(
              clipper: const _NavBarClipper(),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: const SizedBox.expand(),
              ),
            ),
          ),

          Positioned.fill(child: CustomPaint(painter: _NavBarPainter())),

          Positioned(
            left: 0,
            right: 0,
            top: 38,
            bottom: 0,
            child: Row(
              children: [
                Expanded(
                  child: Center(
                    child: Pressable(
                                          child: Pressable(
                      onTap: goToMyLocation,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: locating
                            ? const SizedBox(
                                width: 26,
                                height: 26,
                                child: Padding(
                                  padding: EdgeInsets.all(3),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : Icon(
                                usingGps
                                    ? Icons.my_location
                                    : Icons.location_searching,
                                color: Colors.white,
                                size: 26,
                              ),
                      ),
                    ),
                    ),
                  ),
                ),
                const SizedBox(width: 120),
                Expanded(
                  child: Center(
                    child: Pressable(
                      onTap: openCities,
                      child: const Padding(
                        padding: EdgeInsets.all(10),
                        child: Icon(
                          Icons.format_list_bulleted,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Tombol + dari kaca bening
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Pressable(
                pressedScale: 0.9,
                onTap: searchCity,
                child: Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.18),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withOpacity(0.92),
                              Colors.white.withOpacity(0.60),
                            ],
                          ),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.9),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Color(0xFF1F7F95),
                          size: 36,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  } 
}
    

// Lengkung lintasan matahari dengan titik matahari di atasnya
class _SunArcPainter extends CustomPainter {
  final double progress;
  final bool isNight;

  _SunArcPainter({required this.progress, required this.isNight});

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min((size.width - 60) / 2, size.height - 44);
    final center = Offset(size.width / 2, size.height - 30);
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withOpacity(0.28);

    canvas.drawArc(rect, math.pi, math.pi, false, track);

    // Garis cakrawala
    canvas.drawLine(
      Offset(center.dx - radius - 6, center.dy),
      Offset(center.dx + radius + 6, center.dy),
      Paint()
        ..strokeWidth = 1
        ..color = Colors.white.withOpacity(0.3),
    );

    if (progress > 0) {
      canvas.drawArc(
        rect,
        math.pi,
        math.pi * progress,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFFFD34D),
      );
    }

    final angle = math.pi + math.pi * progress;
    final sun = Offset(
      center.dx + math.cos(angle) * radius,
      center.dy + math.sin(angle) * radius,
    );

    canvas.drawCircle(
      sun,
      15,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0x88FFE27A),
            const Color(0x00FFE27A),
          ],
        ).createShader(Rect.fromCircle(center: sun, radius: 15)),
    );

    canvas.drawCircle(
      sun,
      6.5,
      Paint()
        ..color = isNight ? const Color(0xFFDDE6FF) : const Color(0xFFFFC93C),
    );
  }

  @override
  bool shouldRepaint(covariant _SunArcPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isNight != isNight;
  }
}

// Bentuk menu bawah: batang dengan tonjolan bulat di tengah
Path _navBarPath(Size size) {
  final w = size.width;
  final h = size.height;

  const barTop = 26.0;

  final bar = Path()
    ..addRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(0, barTop, w, h - barTop),
        topLeft: const Radius.circular(28),
        topRight: const Radius.circular(28),
      ),
    );

  final bump = Path()
    ..addOval(Rect.fromCircle(center: Offset(w / 2, barTop + 4), radius: 46));

  return Path.combine(PathOperation.union, bar, bump);
}

// Memotong lapisan buram agar mengikuti bentuk menu
class _NavBarClipper extends CustomClipper<Path> {
  const _NavBarClipper();

  @override
  Path getClip(Size size) => _navBarPath(size);

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// Warna kaca: tembus pandang, ada kilau di bagian atas dan tepi yang bercahaya
class _NavBarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final shape = _navBarPath(size);
    final bounds = Offset.zero & size;

    // Isi kaca
    canvas.drawPath(
      shape,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withOpacity(0.30),
            const Color(0xFF52C9EC).withOpacity(0.22),
          ],
        ).createShader(bounds),
    );

    // Kilau di separuh bagian atas
    canvas.save();
    canvas.clipPath(shape);

    final gloss = Rect.fromLTWH(0, 0, size.width, size.height * 0.5);

    canvas.drawRect(
      gloss,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withOpacity(0.30),
            Colors.white.withOpacity(0.0),
          ],
        ).createShader(gloss),
    );

    canvas.restore();

    canvas.drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withOpacity(0.85),
            Colors.white.withOpacity(0.20),
          ],
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(covariant _NavBarPainter oldDelegate) => false;
}