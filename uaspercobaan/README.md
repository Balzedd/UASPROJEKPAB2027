# SkyCast

Aplikasi informasi cuaca real-time berbasis Flutter. Data cuaca diambil dari
[OpenWeatherMap API](https://openweathermap.org/api).

## Fitur

- Cuaca saat ini: suhu, kondisi, kelembapan, kecepatan angin, suhu maksimum hari ini
- Prakiraan 5 hari ke depan, dikelompokkan menurut waktu setempat kota
- Halaman detail per hari (suhu maksimum dan minimum harian)
- Pilih beberapa kota dari daftar, atau cari kota **di seluruh dunia** (Geocoding API OpenWeatherMap). Kota dengan nama sama, misalnya Paris di Prancis dan Paris di Texas, dibedakan lewat koordinat
- Warna kartu cuaca menyesuaikan kondisi (cerah, berawan, hujan, badai, salju, kabut, malam)
- Pesan kesalahan yang jelas (tanpa koneksi, kota tidak ditemukan, API key tidak valid)
- Tarik layar ke bawah untuk memuat ulang

## Menjalankan

1. Pasang [Flutter](https://docs.flutter.dev/get-started/install).
2. Buat API key gratis di OpenWeatherMap. Key baru butuh beberapa menit sebelum aktif.
3. Jalankan:

   ```bash
   flutter pub get
   flutter run --dart-define=OWM_API_KEY=KEY_KAMU
   ```

   Atau isi `defaultValue` di `lib/config.dart`. Jangan mengunggah key pribadi
   ke repositori publik.

4. Membuat APK:

   ```bash
   flutter build apk --dart-define=OWM_API_KEY=KEY_KAMU
   ```

## Struktur

```
lib/
├── main.dart               titik masuk aplikasi
├── config.dart             API key
├── weather_service.dart    pemanggilan API dan penanganan error
├── models/
│   ├── city.dart           daftar kota (beserta koordinat)
│   ├── constants.dart      warna tema
│   └── weather_theme.dart  gradien dan teks sesuai cuaca
└── ui/
    ├── get_started.dart    layar pembuka
    ├── welcome.dart        pilih kota
    ├── city_search.dart    pencarian kota seluruh dunia
    ├── home.dart           beranda cuaca
    └── detail_page.dart    detail prakiraan per hari
```

## Teknologi

Flutter, Dart, paket `http` dan `intl`, OpenWeatherMap (Current Weather,
5 Day Forecast, dan Geocoding).
