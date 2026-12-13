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
}
