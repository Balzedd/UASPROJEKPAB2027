import 'package:flutter/material.dart';

/// Gradien kartu cuaca yang menyesuaikan kode ikon OpenWeatherMap,
/// misalnya "01d" (cerah siang) atau "10n" (hujan malam).
List<Color> weatherGradient(String icon) {
  final isNight = icon.endsWith('n');
  final code = icon.length >= 2 ? icon.substring(0, 2) : '';

  switch (code) {
    case '01': // cerah
    case '02': // sedikit berawan
      return isNight
          ? const [Color(0xff3B4A8C), Color(0xff1B2455)]
          : const [Color(0xff56B4F5), Color(0xff2F80ED)];
    case '03': // berawan
    case '04': // mendung
      return const [Color(0xff8FA6C8), Color(0xff5F7BA3)];
    case '09': // gerimis
    case '10': // hujan
      return const [Color(0xff5B7FA6), Color(0xff34506F)];
    case '11': // badai petir
      return const [Color(0xff5A4E8C), Color(0xff2F2757)];
    case '13': // salju
      return const [Color(0xff8DB4DD), Color(0xff5F8FC2)];
    case '50': // kabut
      return const [Color(0xffA0AAB8), Color(0xff737D8C)];
    default:
      return const [Color(0xff83ADF5), Color(0xff527DDA)];
  }
}

/// Kalimat singkat sesuai suhu (derajat Celsius).
String comfortText(double temperature) {
  if (temperature < 20) return 'Terasa sejuk';
  if (temperature < 30) return 'Terasa nyaman';
  return 'Terasa panas';
}

/// Warna latar layar (tiga warna, atas ke bawah) menurut kode ikon cuaca.
List<Color> skyColors(String icon) {
  final isNight = icon.endsWith('n');
  final code = icon.length >= 2 ? icon.substring(0, 2) : '';

  switch (code) {
    case '01':
      return isNight
          ? const [Color(0xff1F3A73), Color(0xff152A59), Color(0xff0C1A3C)]
          : const [Color(0xff59C3D9), Color(0xff35A5C0), Color(0xff2582A0)];
    case '02':
    case '03':
    case '04':
      return isNight
          ? const [Color(0xff2B4A6F), Color(0xff1F3858), Color(0xff14263F)]
          : const [Color(0xff6DB3C7), Color(0xff4F94AC), Color(0xff3A7690)];
    case '09':
    case '10':
      return isNight
          ? const [Color(0xff2B4A6F), Color(0xff1F3858), Color(0xff14263F)]
          : const [Color(0xff5C8FA8), Color(0xff42708A), Color(0xff2D5068)];
    case '11':
      return const [Color(0xff4A4F85), Color(0xff353A68), Color(0xff22264A)];
    case '13':
      return const [Color(0xff9CCBE2), Color(0xff72A9C9), Color(0xff527F9F)];
    case '50':
      return const [Color(0xff9AB0BC), Color(0xff7C93A1), Color(0xff627887)];
    default:
      return const [Color(0xff59C3D9), Color(0xff35A5C0), Color(0xff2582A0)];
  }
}

/// Dua warna untuk kartu kota (daftar "Weather in other cities").
List<Color> cardColors(String icon) {
  final isNight = icon.endsWith('n');
  final code = icon.length >= 2 ? icon.substring(0, 2) : '';

  if (isNight && (code == '01' || code == '02')) {
    return const [Color(0xff3C5A9A), Color(0xff27407A)];
  }

  switch (code) {
    case '01':
      return const [Color(0xff55CBF0), Color(0xff2FA8DA)];
    case '02':
    case '03':
    case '04':
      return const [Color(0xff6FC0DD), Color(0xff4B9FC4)];
    case '09':
    case '10':
      return const [Color(0xff5A9CBF), Color(0xff3C7599)];
    case '11':
      return const [Color(0xff6F73B5), Color(0xff4A4E8E)];
    case '13':
      return const [Color(0xff8CC8E8), Color(0xff5EA3CB)];
    case '50':
      return const [Color(0xff9BB5C4), Color(0xff7794A6)];
    default:
      return const [Color(0xff55CBF0), Color(0xff2FA8DA)];
  }
}

/// Arah angin dari derajat, misalnya 67 menjadi "ENE".
String windDirection(num degrees) {
  const names = [
    'N', 'NNE', 'NE', 'ENE', 'E', 'ESE', 'SE', 'SSE',
    'S', 'SSW', 'SW', 'WSW', 'W', 'WNW', 'NW', 'NNW',
  ];

  final index = ((degrees + 11.25) / 22.5).floor() % 16;

  return names[index];
}

/// Sebutan kekuatan angin (skala Beaufort) dari kecepatan dalam m/s.
String windDescription(num metersPerSecond) {
  if (metersPerSecond < 0.5) return 'Calm';
  if (metersPerSecond < 1.6) return 'Light Air';
  if (metersPerSecond < 3.4) return 'Light Breeze';
  if (metersPerSecond < 5.5) return 'Gentle Breeze';
  if (metersPerSecond < 8.0) return 'Moderate Breeze';
  if (metersPerSecond < 10.8) return 'Fresh Breeze';
  if (metersPerSecond < 13.9) return 'Strong Breeze';
  if (metersPerSecond < 17.2) return 'Near Gale';
  if (metersPerSecond < 20.8) return 'Gale';
  return 'Storm';
}

/// Sebutan indeks kualitas udara OpenWeatherMap (1 sampai 5).
String aqiLabel(int aqi) {
  switch (aqi) {
    case 1:
      return 'Good';
    case 2:
      return 'Fair';
    case 3:
      return 'Moderate';
    case 4:
      return 'Poor';
    case 5:
      return 'Very Poor';
    default:
      return 'Unknown';
  }
}

/// Huruf pertama menjadi kapital: "hujan ringan" menjadi "Hujan ringan".
String capitalize(String text) {
  if (text.isEmpty) return text;

  return text[0].toUpperCase() + text.substring(1);
}
