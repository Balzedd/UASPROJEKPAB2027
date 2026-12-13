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
