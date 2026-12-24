import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:projekuas_skycast/config.dart';
import 'package:projekuas_skycast/models/city.dart';

/// Error dengan pesan yang sudah ramah dibaca pengguna.
class WeatherException implements Exception {
  final String message;

  const WeatherException(this.message);

  @override
  String toString() => message;
}

class WeatherService {
  static const String _host = 'api.openweathermap.org';

  /// Cuaca saat ini untuk [city].
  Future<Map<String, dynamic>> getCurrent(City city) async {
    final data = await _getJson(
      Uri.https(_host, '/data/2.5/weather', _weatherParams(city)),
      city.city,
    );

    return _asMap(data);
  }

  /// Prakiraan 5 hari (interval 3 jam) untuk [city].
  Future<Map<String, dynamic>> getForecast(City city) async {
    final data = await _getJson(
      Uri.https(_host, '/data/2.5/forecast', _weatherParams(city)),
      city.city,
    );

    return _asMap(data);
  }

  /// Kualitas udara untuk [city]. Datanya pelengkap, jadi jika gagal
  /// (tidak ada koneksi, API tidak mengizinkan, dan sebagainya) hasilnya
  /// null dan beranda tetap tampil tanpa kartu kualitas udara.
  Future<Map<String, dynamic>?> getAirQuality(City city) async {
    final lat = city.lat;
    final lon = city.lon;

    if (lat == null || lon == null) return null;

    try {
      final data = await _getJson(
        Uri.https(_host, '/data/2.5/air_pollution', {
          'lat': lat.toString(),
          'lon': lon.toString(),
          'appid': Config.apiKey,
        }),
        city.city,
      );

      return data is Map<String, dynamic> ? data : null;
    } catch (_) {
      return null;
    }
  }
   
  Future<City> cityFromCoordinates(double lat, double lon) async {
    try {
      final data = await _getJson(
        Uri.https(_host, '/geo/1.0/reverse', {
          'lat': lat.toString(),
          'lon': lon.toString(),
          'limit': '1',
          'appid': Config.apiKey,
        }),
        'lokasi',
      );

      if (data is List && data.isNotEmpty && data[0] is Map) {
        final item = data[0] as Map;
        final name = item['name']?.toString() ?? '';

        if (name.isNotEmpty) {
          return City(
            isSelected: false,
            city: name,
            country: item['country']?.toString() ?? '',
            isDefault: false,
            state: item['state']?.toString(),
            lat: lat,
            lon: lon,
          );
        }
      }
    } catch (_) {
      // Pakai nama cadangan di bawah
    }

    return City(
      isSelected: false,
      city: 'Lokasi saya',
      country: '',
      isDefault: false,
      lat: lat,
      lon: lon,
    );
  }

  /// Mencari kota di seluruh dunia berdasarkan nama (Geocoding API).
  Future<List<City>> searchCities(String query) async {
    final text = query.trim();

    if (text.isEmpty) return [];

    final data = await _getJson(
      Uri.https(_host, '/geo/1.0/direct', {
        'q': text,
        'limit': '8',
        'appid': Config.apiKey,
      }),
      text,
    );

    if (data is! List) {
      throw const WeatherException('Format data dari server tidak valid.');
    }

    final results = <City>[];
    final seen = <String>{};

    for (final item in data) {
      if (item is! Map) continue;

      final name = item['name']?.toString() ?? '';
      final lat = item['lat'];
      final lon = item['lon'];

      if (name.isEmpty || lat is! num || lon is! num) continue;

      final country = item['country']?.toString() ?? '';
      final state = item['state']?.toString();

      // Hasil yang sama persis tidak ditampilkan dua kali
      if (!seen.add('$name|${state ?? ''}|$country')) continue;

      results.add(
        City(
          isSelected: false,
          city: name,
          country: country,
          isDefault: false,
          state: state,
          lat: lat.toDouble(),
          lon: lon.toDouble(),
        ),
      );
    }

    return results;
  }

  // Memakai koordinat jika ada, supaya tidak tertukar dengan kota
  // lain yang namanya sama. Jika tidak ada, memakai nama kota.
  Map<String, String> _weatherParams(City city) {
    final lat = city.lat;
    final lon = city.lon;

    final params = <String, String>{
      'appid': Config.apiKey,
      'units': 'metric',
      'lang': 'id',
    };

    if (lat != null && lon != null) {
      params['lat'] = lat.toString();
      params['lon'] = lon.toString();
    } else {
      params['q'] = city.city;
    }

    return params;
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is! Map<String, dynamic>) {
      throw const WeatherException('Format data dari server tidak valid.');
    }

    return data;
  }

  Future<dynamic> _getJson(Uri url, String label) async {
    if (Config.apiKey.isEmpty) {
      throw const WeatherException(
        'API key belum diatur. Isi di lib/config.dart atau jalankan '
        'dengan --dart-define=OWM_API_KEY=KEY_KAMU.',
      );
    }

    final http.Response response;

    try {
      response = await http.get(url).timeout(const Duration(seconds: 15));
    } catch (_) {
      throw const WeatherException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet kamu.',
      );
    }

    switch (response.statusCode) {
      case 200:
        break;
      case 401:
        throw const WeatherException(
          'API key tidak valid atau belum aktif. Key baru butuh beberapa '
          'menit sebelum bisa dipakai.',
        );
      case 404:
        throw WeatherException('Kota "$label" tidak ditemukan.');
      case 429:
        throw const WeatherException(
          'Terlalu banyak permintaan. Coba lagi beberapa saat lagi.',
        );
      default:
        throw WeatherException(
          'Gagal mengambil data cuaca (kode ${response.statusCode}).',
        );
    }

    try {
      return jsonDecode(response.body);
    } catch (_) {
      throw const WeatherException('Format data dari server tidak valid.');
    }
  }
}
