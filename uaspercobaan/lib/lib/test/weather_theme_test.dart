import 'package:flutter_test/flutter_test.dart';
import 'package:projekuas_skycast/models/weather_theme.dart';

void main() {
  test('gradien selalu berisi dua warna', () {
    const icons = [
      '01d', '01n', '02d', '03d', '04n', '09d',
      '10d', '11d', '13d', '50d', 'xx', '',
    ];

    for (final icon in icons) {
      expect(weatherGradient(icon).length, 2, reason: 'ikon "$icon"');
    }
  });

  test('gradien malam berbeda dari siang untuk cuaca cerah', () {
    expect(weatherGradient('01n'), isNot(equals(weatherGradient('01d'))));
  });

  test('teks kenyamanan sesuai suhu', () {
    expect(comfortText(15), 'Terasa sejuk');
    expect(comfortText(26), 'Terasa nyaman');
    expect(comfortText(34), 'Terasa panas');
  });

  test('warna latar selalu tiga warna dan kartu dua warna', () {
    const icons = ['01d', '01n', '03d', '09d', '11d', '13d', '50d', 'xx', ''];

    for (final icon in icons) {
      expect(skyColors(icon).length, 3, reason: 'ikon "$icon"');
      expect(cardColors(icon).length, 2, reason: 'ikon "$icon"');
    }
  });

  test('arah angin dari derajat', () {
    expect(windDirection(0), 'N');
    expect(windDirection(67), 'ENE');
    expect(windDirection(180), 'S');
    expect(windDirection(359), 'N');
  });

  test('sebutan kekuatan angin', () {
    expect(windDescription(0.2), 'Calm');
    expect(windDescription(2), 'Light Breeze');
    expect(windDescription(9), 'Fresh Breeze');
    expect(windDescription(30), 'Storm');
  });

  test('sebutan kualitas udara dan huruf kapital', () {
    expect(aqiLabel(1), 'Good');
    expect(aqiLabel(5), 'Very Poor');
    expect(aqiLabel(9), 'Unknown');
    expect(capitalize('hujan ringan'), 'Hujan ringan');
    expect(capitalize(''), '');
  });
}
