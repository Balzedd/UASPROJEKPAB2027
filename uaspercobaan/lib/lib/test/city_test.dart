import 'package:flutter_test/flutter_test.dart';
import 'package:projekuas_skycast/models/city.dart';

void main() {
  test('kota yang sama tidak didaftarkan dua kali', () {
    final before = City.citiesList.length;

    final jakarta = City(
      isSelected: false,
      city: 'Jakarta',
      country: 'ID',
      isDefault: false,
      state: 'Jakarta',
      lat: -6.1753924,
      lon: 106.8271528,
    );

    final result = City.register(jakarta);

    expect(City.citiesList.length, before);
    expect(identical(result, jakarta), isFalse);
    expect(result.city, 'Jakarta');
  });

  test('kota baru dari pencarian masuk setelah kota bawaan', () {
    final nuuk = City(
      isSelected: false,
      city: 'Nuuk',
      country: 'GL',
      isDefault: false,
      lat: 64.1835,
      lon: -51.7216,
    );

    final result = City.register(nuuk);

    expect(identical(result, nuuk), isTrue);
    expect(City.citiesList.first.isDefault, isTrue);
    expect(City.citiesList[1], nuuk);
  });

  test('kota dengan nama sama tetapi tempat berbeda dianggap berbeda', () {
    final paris = City.citiesList.firstWhere((c) => c.city == 'Paris');

    final parisTexas = City(
      isSelected: false,
      city: 'Paris',
      country: 'US',
      isDefault: false,
      state: 'Texas',
      lat: 33.6609,
      lon: -95.5555,
    );

    expect(paris.isSameAs(parisTexas), isFalse);
  });

  test('keterangan kota memuat provinsi dan nama negara', () {
    final city = City(
      isSelected: false,
      city: 'Palembang',
      country: 'ID',
      isDefault: false,
      state: 'South Sumatra',
    );

    expect(city.subtitle, 'South Sumatra, Indonesia');
    expect(countryName('xx'), 'xx');
  });
}
