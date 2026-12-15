import 'dart:math' as math;

import 'package:intl/intl.dart';

double _num(dynamic value, [double fallback = 0]) {
  return value is num ? value.toDouble() : fallback;
}

int _int(dynamic value, [int fallback = 0]) {
  return value is num ? value.round() : fallback;
}

Map<dynamic, dynamic> _map(dynamic value) {
  return value is Map ? value : const {};
}

/// Satu titik prakiraan: per jam ("Now", "1 PM") atau per hari ("Mon").
class ForecastPoint {
  final String label;
  final double temp;
  final String icon;
  final String description;

  /// Peluang hujan, 0 sampai 100.
  final int rainChance;

  final double? tempMax;
  final double? tempMin;

  const ForecastPoint({
    required this.label,
    required this.temp,
    required this.icon,
    required this.description,
    this.rainChance = 0,
    this.tempMax,
    this.tempMin,
  });
}

ForecastPoint _slotPoint(Map<dynamic, dynamic> raw, String label) {
  final main = _map(raw['main']);
  final weatherList = raw['weather'];
  final weather =
      weatherList is List && weatherList.isNotEmpty ? _map(weatherList[0]) : const {};

  return ForecastPoint(
    label: label,
    temp: _num(main['temp']),
    icon: weather['icon']?.toString() ?? '01d',
    description: weather['description']?.toString() ?? '',
    rainChance: (_num(raw['pop']) * 100).round(),
  );
}

/// Semua data cuaca satu kota yang ditampilkan di beranda.
class WeatherData {
  final double temp;
  final double feelsLike;
  final double maxTemp;
  final double minTemp;
  final String description;
  final String icon;

  /// Kecepatan angin dalam km/jam dan m/detik, serta arahnya (derajat).
  final double windKmh;
  final double windMs;
  final int windDeg;

  final int humidity;
  final int clouds;
  final int pressure;
  final double visibilityKm;

  /// Waktu matahari terbit dan terbenam (detik sejak 1970, UTC).
  final int sunrise;
  final int sunset;

  /// Selisih zona waktu kota dari UTC, dalam detik.
  final int timezoneOffset;

  /// Singkatan hari ini menurut waktu kota, misalnya "Mon".
  final String dayLabel;

  final List<ForecastPoint> hourly;
  final List<ForecastPoint> daily;

  /// Kualitas udara (1 sampai 5) dan PM2.5; null jika tidak tersedia.
  final int? aqi;
  final double? pm25;

  const WeatherData({
    required this.temp,
    required this.feelsLike,
    required this.maxTemp,
    required this.minTemp,
    required this.description,
    required this.icon,
    required this.windKmh,
    required this.windMs,
    required this.windDeg,
    required this.humidity,
    required this.clouds,
    required this.pressure,
    required this.visibilityKm,
    required this.sunrise,
    required this.sunset,
    required this.timezoneOffset,
    required this.dayLabel,
    required this.hourly,
    required this.daily,
    this.aqi,
    this.pm25,
  });

  /// Menyusun data dari tiga jawaban OpenWeatherMap: cuaca saat ini,
  /// prakiraan 5 hari, dan (opsional) kualitas udara.
  ///
  /// [now] hanya dipakai untuk pengujian.
  factory WeatherData.fromJson(
    Map<String, dynamic> current,
    Map<String, dynamic> forecast,
    Map<String, dynamic>? air, {
    DateTime? now,
  }) {
    final main = _map(current['main']);
    final wind = _map(current['wind']);
    final sys = _map(current['sys']);
    final clouds = _map(current['clouds']);

    final weatherList = current['weather'];

    if (weatherList is! List || weatherList.isEmpty) {
      throw const FormatException('Data cuaca tidak ditemukan.');
    }

    final weather = _map(weatherList[0]);

    final tz = _int(current['timezone']);
    final temp = _num(main['temp']);

    final nowLocal = (now ?? DateTime.now()).toUtc().add(Duration(seconds: tz));
    final todayKey = DateFormat('yyyy-MM-dd').format(nowLocal);

    // Prakiraan dikelompokkan menurut tanggal setempat
    final rawList = forecast['list'];
    final items = rawList is List ? rawList : const [];

    final bestSlot = <String, Map<dynamic, dynamic>>{};
    final bestDistance = <String, int>{};
    final dayMax = <String, double>{};
    final dayMin = <String, double>{};
    final dayRain = <String, double>{};
    final hourly = <ForecastPoint>[];

    for (final raw in items) {
      if (raw is! Map) continue;

      final dt = raw['dt'];
      if (dt is! num) continue;

      final local = DateTime.fromMillisecondsSinceEpoch(
        (dt.toInt() + tz) * 1000,
        isUtc: true,
      );

      final key = DateFormat('yyyy-MM-dd').format(local);

      final slotMain = _map(raw['main']);
      final slotMax = _num(slotMain['temp_max']);
      final slotMin = _num(slotMain['temp_min']);

      dayMax[key] = math.max(dayMax[key] ?? slotMax, slotMax);
      dayMin[key] = math.min(dayMin[key] ?? slotMin, slotMin);
      dayRain[key] = math.max(dayRain[key] ?? 0, _num(raw['pop']));

      // Data yang mewakili hari itu: yang paling dekat pukul 12 siang
      final distance = (local.hour - 12).abs();

      if (!bestDistance.containsKey(key) || distance < bestDistance[key]!) {
        bestDistance[key] = distance;
        bestSlot[key] = raw;
      }

      if (hourly.length < 7) {
        hourly.add(_slotPoint(raw, DateFormat('h a').format(local)));
      }
    }

    final daily = bestSlot.entries.map((entry) {
      final point = _slotPoint(
        entry.value,
        DateFormat('EEE').format(DateTime.parse(entry.key)),
      );

      return ForecastPoint(
        label: point.label,
        temp: point.temp,
        icon: point.icon,
        description: point.description,
        rainChance: ((dayRain[entry.key] ?? 0) * 100).round(),
        tempMax: dayMax[entry.key],
        tempMin: dayMin[entry.key],
      );
    }).toList();

    final description = weather['description']?.toString() ?? '';
    final icon = weather['icon']?.toString() ?? '01d';

    final todayMax = dayMax[todayKey] ?? _num(main['temp_max'], temp);
    final todayMin = dayMin[todayKey] ?? _num(main['temp_min'], temp);

    // Titik pertama per jam adalah kondisi saat ini
    hourly.insert(
      0,
      ForecastPoint(
        label: 'Now',
        temp: temp,
        icon: icon,
        description: description,
        rainChance: hourly.isNotEmpty ? hourly.first.rainChance : 0,
      ),
    );

    // Kualitas udara (boleh tidak ada)
    int? aqi;
    double? pm25;

    final airList = air?['list'];

    if (airList is List && airList.isNotEmpty) {
      final entry = _map(airList[0]);

      final aqiValue = _map(entry['main'])['aqi'];
      final pmValue = _map(entry['components'])['pm2_5'];

      aqi = aqiValue is num ? aqiValue.round() : null;
      pm25 = pmValue is num ? pmValue.toDouble() : null;
    }

    final windMs = _num(wind['speed']);

    return WeatherData(
      temp: temp,
      feelsLike: _num(main['feels_like'], temp),
      maxTemp: math.max(todayMax, temp),
      minTemp: math.min(todayMin, temp),
      description: description,
      icon: icon,
      windKmh: windMs * 3.6,
      windMs: windMs,
      windDeg: _int(wind['deg']),
      humidity: _int(main['humidity']),
      clouds: _int(clouds['all']),
      pressure: _int(main['pressure']),
      visibilityKm: _num(current['visibility'], 10000) / 1000,
      sunrise: _int(sys['sunrise']),
      sunset: _int(sys['sunset']),
      timezoneOffset: tz,
      dayLabel: DateFormat('EEE').format(nowLocal),
      hourly: hourly,
      daily: daily,
      aqi: aqi,
      pm25: pm25,
    );
  }
}
