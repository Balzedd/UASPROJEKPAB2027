# SkyCast

Aplikasi informasi cuaca real-time berbasis Flutter. Data cuaca diambil dari
[OpenWeatherMap API](https://openweathermap.org/api).

## Fitur

- Tampilan bergaya kaca (glassmorphism) dengan ikon cuaca 3D yang digambar dengan kode
- Beranda: kota, suhu besar, kondisi, suhu tertinggi/terendah, dan jam real time menurut zona waktu kota
- Panel bawah yang bisa ditarik naik: prakiraan per jam dan mingguan (ketuk salah satu untuk melihat cuaca pada waktu itu), kualitas udara, detail cuaca (terasa seperti, angin, kelembapan, awan, tekanan, jarak pandang), serta lintasan matahari terbit dan terbenam
- Latar dan efek animasi mengikuti cuaca: hujan, hujan petir (kilat dan sambaran), salju, awan berarak, kabut, matahari, dan bintang di malam hari
- "Weather in other cities": daftar kota tersimpan beserta cuaca masing-masing; geser ke kiri untuk menghapus
- Cari kota **di seluruh dunia** (Geocoding API OpenWeatherMap). Kota bernama sama, misalnya Paris di Prancis dan di Texas, dibedakan lewat koordinat
- Animasi antarmuka: perpindahan layar, efek tombol saat ditekan, daftar yang muncul berurutan, angka suhu berhitung naik, dan ikon yang melayang pelan. Semua berhenti otomatis jika animasi dimatikan di pengaturan perangkat
- Pesan kesalahan yang jelas (tanpa koneksi, kota tidak ditemukan, API key tidak valid)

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
│   ├── city.dart           daftar kota (beserta koordinat) dan kota tersimpan
│   ├── weather_data.dart   data cuaca satu kota, hasil olahan dari API
│   └── weather_theme.dart  warna latar, arah angin, kualitas udara
└── ui/
    ├── get_started.dart    layar pembuka
    ├── home.dart           beranda dan panel prakiraan
    ├── cities_page.dart    daftar kota tersimpan
    ├── city_search.dart    pencarian kota seluruh dunia
    ├── city_clock.dart     jam real time sesuai zona waktu kota
    ├── weather_icon.dart   ikon cuaca 3D
    ├── weather_effect.dart efek animasi hujan, petir, salju, dll
    └── animations.dart     perpindahan layar, efek tekan, muncul berurutan, dll
```

## Teknologi

Flutter, Dart, paket `http` dan `intl`, OpenWeatherMap (Current Weather,
5 Day Forecast, Air Pollution, dan Geocoding).
