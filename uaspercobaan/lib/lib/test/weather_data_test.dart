import 'package:flutter_test/flutter_test.dart';
import 'package:projekuas_skycast/models/weather_data.dart';

void main() {
  // 14 Des 2026 pukul 03:00 UTC; kota di zona waktu UTC+7 (25200 detik)
  const base = 1797217200;
  const tz = 25200;

  const temps = [28, 30, 29, 27, 26, 25, 24, 26, 29];
  const pops = [0.0, 0.4, 0.0, 0.8, 0.0, 0.0, 0.0, 0.0, 0.1];

  Map<String, dynamic> forecast() {
    return {
      'city': {'timezone': tz},
      'list': [
        for (var i = 0; i < temps.length; i++)
          {
            'dt': base + i * 10800,
            'pop': pops[i],
            'main': {
              'temp': temps[i],
              'temp_max': temps[i] + 1,
              'temp_min': temps[i] - 1,
            },
            'weather': [
              {'icon': i.isOdd ? '10d' : '04d', 'description': 'slot $i'},
            ],
          },
      ],
    };
  }

  Map<String, dynamic> current() {
    return {
      'timezone': tz,
      'visibility': 8000,
      'main': {
        'temp': 28,
        'feels_like': 31,
        'humidity': 84,
        'pressure': 1010,
        'temp_min': 26,
        'temp_max': 30,
      },
      'wind': {'speed': 3.0, 'deg': 67},
      'clouds': {'all': 75},
      'sys': {'sunrise': 1797199200, 'sunset': 1797243600},
      'weather': [
        {'icon': '04d', 'description': 'awan mendung'},
      ],
    };
  }

  final now = DateTime.utc(2026, 12, 14, 2, 30);

  test('data saat ini terbaca dengan benar', () {
    final d = WeatherData.fromJson(current(), forecast(), null, now: now);

    expect(d.temp, 28);
    expect(d.feelsLike, 31);
    expect(d.humidity, 84);
    expect(d.pressure, 1010);
    expect(d.clouds, 75);
    expect(d.windDeg, 67);
    expect(d.windMs, 3.0);
    expect(d.windKmh, closeTo(10.8, 0.001));
    expect(d.visibilityKm, 8);
    expect(d.timezoneOffset, tz);
    expect(d.description, 'awan mendung');
    expect(d.icon, '04d');
    expect(d.aqi, isNull);
  });

  test('prakiraan per jam dimulai dari "Now" lalu jam setempat', () {
    final d = WeatherData.fromJson(current(), forecast(), null, now: now);

    expect(d.hourly.length, 8);
    expect(d.hourly.first.label, 'Now');
    expect(d.hourly[1].label, '10 AM');
    expect(d.hourly[2].label, '1 PM');
    expect(d.hourly[7].label, '4 AM');

    // Peluang hujan slot pertama dipakai untuk "Now"
    expect(d.hourly.first.rainChance, 0);
    expect(d.hourly[2].rainChance, 40);
  });

  test('prakiraan harian memakai waktu setempat dan data dekat pukul 12', () {
    final d = WeatherData.fromJson(current(), forecast(), null, now: now);

    expect(d.daily.length, 2);

    expect(d.daily[0].label, 'Mon');
    expect(d.daily[0].temp, 30);
    expect(d.daily[0].tempMax, 31);
    expect(d.daily[0].tempMin, 25);
    expect(d.daily[0].rainChance, 80);

    expect(d.daily[1].label, 'Tue');
    expect(d.daily[1].temp, 29);
    expect(d.daily[1].tempMax, 30);
    expect(d.daily[1].tempMin, 23);
    expect(d.daily[1].rainChance, 10);
  });

  test('suhu tertinggi dan terendah hari ini', () {
    final d = WeatherData.fromJson(current(), forecast(), null, now: now);

    expect(d.dayLabel, 'Mon');
    expect(d.maxTemp, 31);
    expect(d.minTemp, 25);
  });

  test('kualitas udara dibaca jika tersedia', () {
    final air = {
      'list': [
        {
          'main': {'aqi': 2},
          'components': {'pm2_5': 8.5},
        },
      ],
    };

    final d = WeatherData.fromJson(current(), forecast(), air, now: now);

    expect(d.aqi, 2);
    expect(d.pm25, 8.5);
  });

  test('data tanpa kondisi cuaca ditolak', () {
    final broken = current()..['weather'] = [];

    expect(
      () => WeatherData.fromJson(broken, forecast(), null, now: now),
      throwsA(isA<FormatException>()),
    );
  });
}
