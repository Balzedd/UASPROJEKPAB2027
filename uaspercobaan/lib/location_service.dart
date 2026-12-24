import 'package:geolocator/geolocator.dart';
import 'package:projekuas_skycast/weather_service.dart';

class LocationService {
  static Future<Position> currentPosition() async {
    final enabled = await Geolocator.isLocationServiceEnabled();

    if (!enabled) {
      throw const WeatherException(
        'Lokasi di HP sedang mati. Nyalakan lokasi (GPS), lalu coba lagi.',
      );
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const WeatherException(
        'Izin lokasi ditolak. Izinkan lokasi untuk melihat cuaca di tempatmu.',
      );
    }

    if (permission == LocationPermission.deniedForever) {
      throw const WeatherException(
        'Izin lokasi diblokir. Aktifkan lewat Pengaturan > Aplikasi > '
        'SkyCast > Izin > Lokasi.',
      );
    }

    try {
      
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (_) {
      throw const WeatherException(
        'Tidak bisa menentukan lokasi. Coba lagi di tempat yang sinyalnya lebih baik.',
      );
    }
  }
}