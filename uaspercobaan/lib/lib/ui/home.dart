import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:projekuas_skycast/lib/ui/city_clock.dart';
import 'package:projekuas_skycast/lib/ui/detail_page.dart';
import 'package:projekuas_skycast/lib/ui/welcome.dart';
import 'package:projekuas_skycast/models/city.dart';
import 'package:projekuas_skycast/models/weather_theme.dart';
import 'package:projekuas_skycast/ui/animations.dart';
import 'package:projekuas_skycast/ui/city_search.dart';
import 'package:projekuas_skycast/ui/weather_effect.dart';
import 'package:projekuas_skycast/weather_service.dart';

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final WeatherService _service = WeatherService();

  City selectedCity = City.defaultCity;

  // Nama kota yang sedang ditampilkan
  String get location => selectedCity.city;

  String currentDate = '';
  String description = '';
  String weatherIcon = '01d';

  double temperature = 0;
  double maxTemp = 0;
  double windSpeed = 0;
  int humidity = 0;

  bool loading = true;

  // Selisih zona waktu kota dari UTC (detik), untuk jam dan tanggal setempat
  int? timezoneOffset;
  String errorMessage = '';

  List<City> cities = [City.defaultCity];
  List<Map<String, dynamic>> forecastList = [];

  // Mengubah data menjadi double dengan aman
  double toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return 0.0;
  }

  // Mengubah data menjadi int dengan aman
  int toInt(dynamic value) {
    if (value is num) {
      return value.toInt();
    }
    return 0;
  }

  @override
  void initState() {
    super.initState();

    for (var city in City.getSelectedCities()) {
      if (!cities.contains(city)) {
        cities.add(city);
      }
    }

    currentDate = DateFormat('EEEE, d MMMM').format(DateTime.now());

    fetchWeatherData();
  }

  // Mengambil data cuaca
  Future<void> fetchWeatherData() async {
    setState(() {
      loading = true;
      errorMessage = '';
    });

    try {
      final responses = await Future.wait([
        _service.getCurrent(selectedCity),
        _service.getForecast(selectedCity),
      ]);

      final currentData = responses[0];
      final forecastData = responses[1];

      final mainData = currentData['main'] ?? {};
      final windData = currentData['wind'] ?? {};
      final weatherData = currentData['weather'] as List? ?? [];

      if (weatherData.isEmpty) {
        throw const WeatherException('Data cuaca tidak ditemukan.');
      }

      final List forecastDataList = forecastData['list'] as List? ?? [];

      // Selisih zona waktu kota (detik) agar pengelompokan hari sesuai
      // waktu setempat, bukan UTC.
      final cityData = forecastData['city'];
      final int tzOffset = cityData is Map ? toInt(cityData['timezone']) : 0;

      // Mengelompokkan forecast per tanggal setempat
      final Map<String, Map<String, dynamic>> dailyForecast = {};
      final Map<String, int> bestDistance = {};
      final Map<String, double> dailyMax = {};
      final Map<String, double> dailyMin = {};

      for (var item in forecastDataList) {
        if (item is! Map) continue;

        final dt = item['dt'];
        if (dt is! num) continue;

        final local = DateTime.fromMillisecondsSinceEpoch(
          (dt.toInt() + tzOffset) * 1000,
          isUtc: true,
        );

        final date = DateFormat('yyyy-MM-dd').format(local);

        // Suhu tertinggi dan terendah dari seluruh data hari tersebut
        final itemMain = item['main'] ?? {};
        final slotMax = toDouble(itemMain['temp_max']);
        final slotMin = toDouble(itemMain['temp_min']);

        dailyMax[date] = dailyMax.containsKey(date)
            ? math.max(dailyMax[date]!, slotMax)
            : slotMax;

        dailyMin[date] = dailyMin.containsKey(date)
            ? math.min(dailyMin[date]!, slotMin)
            : slotMin;

        // Data yang ditampilkan: yang paling dekat dengan pukul 12 siang
        final distance = (local.hour - 12).abs();

        if (!bestDistance.containsKey(date) || distance < bestDistance[date]!) {
          bestDistance[date] = distance;
          dailyForecast[date] = Map<String, dynamic>.from(item);
        }
      }

      final List<Map<String, dynamic>> newForecast =
          dailyForecast.entries.map((entry) {
        final item = entry.value;

        final itemMain = item['main'] ?? {};
        final itemWind = item['wind'] ?? {};
        final itemWeather = item['weather'] as List? ?? [];

        final weather = itemWeather.isNotEmpty ? itemWeather[0] : {};

        return {
          'date': entry.key,
          'temp': toDouble(itemMain['temp']),
          'temp_max': dailyMax[entry.key] ?? toDouble(itemMain['temp_max']),
          'temp_min': dailyMin[entry.key] ?? toDouble(itemMain['temp_min']),
          'humidity': toInt(itemMain['humidity']),
          'wind_speed': toDouble(itemWind['speed']) * 3.6,
          'icon': weather['icon']?.toString() ?? '01d',
          'description':
              weather['description']?.toString() ?? 'Tidak diketahui',
        };
      }).toList();

      if (!mounted) return;

      final currentTemp = toDouble(mainData['temp']);

      // Suhu tertinggi hari ini diambil dari prakiraan hari ini
      final todayMax = dailyMax.isNotEmpty
          ? dailyMax[dailyForecast.keys.first]!
          : toDouble(mainData['temp_max']);

      // Zona waktu kota dari data cuaca saat ini
      final tzValue = currentData['timezone'];
      final int? cityOffset = tzValue is num ? tzValue.toInt() : null;

      setState(() {
        timezoneOffset = cityOffset;

        // Tanggal mengikuti kota, bukan perangkat
        if (cityOffset != null) {
          currentDate = DateFormat('EEEE, d MMMM').format(
            DateTime.now().toUtc().add(Duration(seconds: cityOffset)),
          );
        }

        temperature = currentTemp;
        maxTemp = math.max(todayMax, currentTemp);
        humidity = toInt(mainData['humidity']);

        windSpeed = toDouble(windData['speed']) * 3.6;

        description = weatherData[0]['description']?.toString() ?? '';

        weatherIcon = weatherData[0]['icon']?.toString() ?? '01d';

        forecastList = newForecast;

        loading = false;
        errorMessage = '';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage = e is WeatherException
            ? e.message
            : 'Terjadi kesalahan saat memuat data. Coba lagi.';
      });
    }
  }

  // Kembali ke menu pilih kota
  void backToCityMenu() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        appRoute(const Welcome()),
      );
    }
  }

  // Nama kota di dropdown. Jika ada dua kota dengan nama sama
  // (misalnya Paris di Prancis dan di Texas), negaranya ikut ditampilkan.
  String cityLabel(City city) {
    final sameName = cities
            .where((c) => c.city.toLowerCase() == city.city.toLowerCase())
            .length >
        1;

    return sameName ? '${city.city}, ${city.subtitle}' : city.city;
  }

  // Mencari kota di seluruh dunia
  Future<void> searchCity() async {
    final picked = await showCitySearch(context);

    if (picked == null || !mounted) return;

    final city = City.register(picked);
    city.isSelected = true;

    setState(() {
      if (!cities.contains(city)) {
        cities.add(city);
      }

      selectedCity = city;
    });

    fetchWeatherData();
  }

  // Widget icon cuaca
  Widget weatherIconWidget(String icon, {double size = 65}) {
    return Image.network(
      'https://openweathermap.org/img/wn/${icon}@2x.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.cloud_outlined,
          size: size * .7,
          color: Colors.white,
        );
      },
    );
  }

  // Widget detail cuaca
  Widget metricCard(
    String title,
    String value,
    String unit,
    IconData icon, {
    int index = 0,
  }) {
    return Expanded(
      child: FadeSlideIn(
          index: index + 4,
          offset: const Offset(0, 0.3),
          child: Container(
            padding: const EdgeInsets.symmetric(
              vertical: 18,
              horizontal: 8,
            ),
            margin: const EdgeInsets.only(right: 9),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(.07),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  icon,
                  color: const Color(0xff6595E8),
                  size: 27,
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 7),
                FittedBox(
                  child: CountUp(
                    value: double.tryParse(value) ?? 0,
                    builder: (context, current) {
                      return Text(
                        '${current.round()}$unit',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff263B59),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          )),
    );
  }

  // Widget forecast yang bisa ditekan
  Widget forecastCard(Map<String, dynamic> item, int index) {
    DateTime date = DateTime.parse(item['date']);

    String day = DateFormat('EEE').format(date);

    return FadeSlideIn(
      index: index + 5,
      offset: const Offset(0.35, 0),
      child: Pressable(
        onTap: () {
          Navigator.push(
            context,
            riseRoute(
              DetailPage(
                forecastList: forecastList,
                selectedId: index,
                location: location,
              ),
            ),
          );
        },
        child: Container(
          width: 90,
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${toDouble(item['temp']).round()}°',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff263B59),
                ),
              ),
              weatherIconWidget(
                item['icon'].toString(),
                size: 55,
              ),
              Text(
                day,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F8FF),

      appBar: AppBar(
        backgroundColor: const Color(0xffF5F8FF),
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: 'Kembali ke pilih kota',
          icon: const Icon(
            Icons.arrow_back,
            color: Color(0xff6595E8),
          ),
          onPressed: backToCityMenu,
        ),
        actions: [
          IconButton(
            tooltip: 'Cari kota',
            icon: const Icon(
              Icons.search,
              color: Color(0xff6595E8),
            ),
            onPressed: searchCity,
          ),
        ],
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: const Color(0xffE4EDFF),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.cloud,
                color: Color(0xff6595E8),
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.location_on,
              color: Color(0xff6595E8),
              size: 20,
            ),
            const SizedBox(width: 5),
            DropdownButtonHideUnderline(
              child: DropdownButton<City>(
                value:
                    cities.contains(selectedCity) ? selectedCity : cities.first,
                icon: const Icon(Icons.keyboard_arrow_down),
                items: cities.map((city) {
                  return DropdownMenuItem<City>(
                    value: city,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 170),
                      child: Text(
                        cityLabel(city),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null && value != selectedCity) {
                    setState(() {
                      selectedCity = value;
                    });

                    fetchWeatherData();
                  }
                },
              ),
            ),
          ],
        ),
      ),

      // Tampilan loading, error, dan cuaca
      body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          child: loading
              ? const Center(
                  key: ValueKey('loading'),
                  child: CircularProgressIndicator(
                    color: Color(0xff6595E8),
                  ),
                )
              : errorMessage.isNotEmpty
                  ? Center(
                      key: const ValueKey('error'),
                      child: Padding(
                        padding: const EdgeInsets.all(25),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.cloud_off,
                              size: 60,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 15),
                            Text(
                              errorMessage,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 15),
                            ElevatedButton(
                              onPressed: fetchWeatherData,
                              child: const Text('Coba Lagi'),
                            ),
                            TextButton(
                              onPressed: searchCity,
                              child: const Text('Cari kota lain'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      key: ValueKey(
                        'content-${selectedCity.city}-${selectedCity.lat}-${selectedCity.lon}',
                      ),
                      onRefresh: fetchWeatherData,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          20,
                          10,
                          20,
                          25,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Nama kota
                            FadeSlideIn(
                                index: 0,
                                child: Text(
                                  location,
                                  style: const TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xff263B59),
                                  ),
                                )),

                            const SizedBox(height: 5),

                            FadeSlideIn(
                                index: 1,
                                child: Text(
                                  currentDate,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Colors.grey,
                                  ),
                                )),

                            const SizedBox(height: 28),

                            // Kartu cuaca utama
                            FadeSlideIn(
                                index: 3,
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(22),
                                  clipBehavior: Clip.antiAlias,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: weatherGradient(weatherIcon),
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(27),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xff6595E8)
                                            .withOpacity(.3),
                                        blurRadius: 20,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: Stack(
                                    fit: StackFit.passthrough,
                                    clipBehavior: Clip.none,
                                    children: [
                                      // Efek cuaca (hujan, petir, salju, dan lainnya)
                                      // menutupi seluruh kartu sampai ke tepinya
                                      Positioned(
                                        left: -22,
                                        top: -22,
                                        right: -22,
                                        bottom: -22,
                                        child: WeatherEffect(icon: weatherIcon),
                                      ),

                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    const Text(
                                                      'Current Weather',
                                                      style: TextStyle(
                                                        color: Colors.white70,
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Text(
                                                      description.isNotEmpty
                                                          ? description[0]
                                                                  .toUpperCase() +
                                                              description
                                                                  .substring(1)
                                                          : 'Unknown',
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 19,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Floating(
                                                child: weatherIconWidget(
                                                  weatherIcon,
                                                  size: 105,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              CountUp(
                                                value: temperature,
                                                builder: (context, current) {
                                                  return Text(
                                                    '${current.round()}°',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 76,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      height: 1,
                                                    ),
                                                  );
                                                },
                                              ),

                                              const Padding(
                                                padding:
                                                    EdgeInsets.only(top: 10),
                                                child: Text(
                                                  'C',
                                                  style: TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 25,
                                                  ),
                                                ),
                                              ),

                                              // Jam real time kota yang dipilih
                                              Expanded(
                                                child: Align(
                                                  alignment: Alignment.topRight,
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            top: 12),
                                                    child: FittedBox(
                                                      fit: BoxFit.scaleDown,
                                                      child: CityClock(
                                                        timezoneOffset:
                                                            timezoneOffset,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            '${comfortText(temperature)} di $location',
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                )),

                            const SizedBox(height: 28),

                            // Weather Details
                            FadeSlideIn(
                                index: 4,
                                child: const Text(
                                  'Weather Details',
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xff263B59),
                                  ),
                                )),

                            const SizedBox(height: 15),

                            Row(
                              children: [
                                metricCard(
                                  'Wind Speed',
                                  windSpeed.round().toString(),
                                  ' km/h',
                                  Icons.air,
                                  index: 0,
                                ),
                                metricCard(
                                  'Humidity',
                                  humidity.toString(),
                                  '%',
                                  Icons.water_drop_outlined,
                                  index: 1,
                                ),
                                metricCard(
                                  'Max Temp',
                                  maxTemp.round().toString(),
                                  '°C',
                                  Icons.thermostat,
                                  index: 2,
                                ),
                              ],
                            ),

                            const SizedBox(height: 30),

                            // Forecast
                            FadeSlideIn(
                                index: 7,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Forecast',
                                      style: TextStyle(
                                        fontSize: 21,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xff263B59),
                                      ),
                                    ),
                                    Text(
                                      'Next 5 Days',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.blue.shade400,
                                      ),
                                    ),
                                  ],
                                )),

                            const SizedBox(height: 15),

                            SizedBox(
                              height: 140,
                              child: forecastList.isEmpty
                                  ? const Center(
                                      child: Text(
                                        'Forecast tidak tersedia',
                                      ),
                                    )
                                  : ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: forecastList.length,
                                      itemBuilder: (context, index) {
                                        return forecastCard(
                                          forecastList[index],
                                          index,
                                        );
                                      },
                                    ),
                            ),

                            const SizedBox(height: 20),

                            Center(
                              child: Text(
                                'APP SkyCast provided by OpenWeatherMap',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.verified,
                                  size: 13,
                                  color: Colors.grey.shade500,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'BALZEDD Dev',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )),
    );
  }
}
