import 'dart:convert';

import 'package:projekuas_skycast/models/city.dart';
import 'package:shared_preferences/shared_preferences.dart';


class CityStorage {
  static const String _key = 'saved_cities_v1';

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);

      if (raw == null) return;

      final decoded = jsonDecode(raw);

      if (decoded is! List) return;

      // Kosongkan pilihan, lalu pilih ulang sesuai data tersimpan
      for (final city in City.citiesList) {
        city.isSelected = false;
      }

      // Dibalik agar urutannya sama dengan saat disimpan
      for (final item in decoded.reversed) {
        if (item is! Map) continue;

        final name = item['city'];
        final country = item['country'];

        if (name is! String || country is! String) continue;

        final state = item['state'];
        final lat = item['lat'];
        final lon = item['lon'];

        final city = City(
          isSelected: true,
          city: name,
          country: country,
          isDefault: false,
          state: state is String ? state : null,
          lat: lat is num ? lat.toDouble() : null,
          lon: lon is num ? lon.toDouble() : null,
        );

        City.register(city).isSelected = true;
      }
    } catch (_) {
      // Pakai daftar bawaan
    }
  }

  static Future<void> save() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final data = City.savedCities
          .where((city) => !city.isDefault)
          .map(
            (city) => {
              'city': city.city,
              'country': city.country,
              'state': city.state,
              'lat': city.lat,
              'lon': city.lon,
            },
          )
          .toList();

      await prefs.setString(_key, jsonEncode(data));
    } catch (_) {
      // Gagal menyimpan tidak boleh membuat aplikasi berhenti
    }
  }
}