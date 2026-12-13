/// Konfigurasi aplikasi.
///
/// API key OpenWeatherMap cukup diubah di satu tempat ini.
/// Cara yang lebih aman (key tidak ikut tersimpan di kode):
///   flutter run --dart-define=OWM_API_KEY=KEY_KAMU
///   flutter build apk --dart-define=OWM_API_KEY=KEY_KAMU
class Config {
  static const String apiKey = String.fromEnvironment(
    'OWM_API_KEY',
    defaultValue: '9e94166ad1f14ddcd2876c1c9920e2ca',
  );
}
