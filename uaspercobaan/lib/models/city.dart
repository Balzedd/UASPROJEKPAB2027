/// Nama negara untuk kode negara ISO yang umum.
/// Kode yang tidak ada di daftar ditampilkan apa adanya.
const Map<String, String> _countryNames = {
  'ID': 'Indonesia',
  'MY': 'Malaysia',
  'SG': 'Singapore',
  'TH': 'Thailand',
  'VN': 'Vietnam',
  'PH': 'Philippines',
  'JP': 'Japan',
  'KR': 'South Korea',
  'CN': 'China',
  'IN': 'India',
  'AU': 'Australia',
  'NZ': 'New Zealand',
  'US': 'United States',
  'CA': 'Canada',
  'GB': 'United Kingdom',
  'FR': 'France',
  'DE': 'Germany',
  'IT': 'Italy',
  'ES': 'Spain',
  'NL': 'Netherlands',
  'BE': 'Belgium',
  'AT': 'Austria',
  'CH': 'Switzerland',
  'SE': 'Sweden',
  'NO': 'Norway',
  'DK': 'Denmark',
  'RU': 'Russia',
  'TR': 'Turkey',
  'SA': 'Saudi Arabia',
  'AE': 'United Arab Emirates',
  'EG': 'Egypt',
  'ZA': 'South Africa',
  'NG': 'Nigeria',
  'KE': 'Kenya',
  'BR': 'Brazil',
  'AR': 'Argentina',
  'MX': 'Mexico',
};

String countryName(String code) => _countryNames[code.toUpperCase()] ?? code;

class City {
  bool isSelected;
  final String city;
  final String country;
  final bool isDefault;

  // Provinsi/negara bagian dan koordinat (untuk kota hasil pencarian
  // maupun kota bawaan). Dengan koordinat, cuaca yang diambil pasti
  // kota yang dimaksud, walaupun ada banyak kota dengan nama yang sama.
  final String? state;
  final double? lat;
  final double? lon;

  City({
    required this.isSelected,
    required this.city,
    required this.country,
    required this.isDefault,
    this.state,
    this.lat,
    this.lon,
  });

  /// Keterangan di bawah nama kota, misalnya "Sumatera Selatan, Indonesia".
  String get subtitle {
    final parts = <String>[];

    final stateName = state;
    if (stateName != null && stateName.isNotEmpty) {
      parts.add(stateName);
    }

    final name = countryName(country);
    if (name.isNotEmpty) {
      parts.add(name);
    }

    return parts.join(', ');
  }

  /// Apakah [other] kota yang sama (koordinat berdekatan, atau nama sama
  /// jika koordinat tidak tersedia).
  bool isSameAs(City other) {
    final lat1 = lat;
    final lon1 = lon;
    final lat2 = other.lat;
    final lon2 = other.lon;

    if (lat1 != null && lon1 != null && lat2 != null && lon2 != null) {
      return (lat1 - lat2).abs() < 0.15 && (lon1 - lon2).abs() < 0.15;
    }

    return city.toLowerCase() == other.city.toLowerCase();
  }

  // Daftar kota
  static List<City> citiesList = [
    City(
        isSelected: false,
        city: 'Palembang',
        country: 'Indonesia',
        isDefault: true,
        lat: -2.9761,
        lon: 104.7754),
    City(
        isSelected: true,
        city: 'Jakarta',
        country: 'Indonesia',
        isDefault: false,
        lat: -6.1754,
        lon: 106.8272),
    City(
        isSelected: false,
        city: 'Bandung',
        country: 'Indonesia',
        isDefault: false,
        lat: -6.9175,
        lon: 107.6191),
    City(
        isSelected: false,
        city: 'Surabaya',
        country: 'Indonesia',
        isDefault: false,
        lat: -7.2459,
        lon: 112.7378),
    City(
        isSelected: false,
        city: 'Yogyakarta',
        country: 'Indonesia',
        isDefault: false,
        lat: -7.7956,
        lon: 110.3695),
    City(
        isSelected: false,
        city: 'Medan',
        country: 'Indonesia',
        isDefault: false,
        lat: 3.5897,
        lon: 98.6738),
    City(
        isSelected: false,
        city: 'Makassar',
        country: 'Indonesia',
        isDefault: false,
        lat: -5.1477,
        lon: 119.4327),
    City(
        isSelected: false,
        city: 'Denpasar',
        country: 'Indonesia',
        isDefault: false,
        lat: -8.6705,
        lon: 115.2126),
    City(
        isSelected: true,
        city: 'Singapore',
        country: 'Singapore',
        isDefault: false,
        lat: 1.2899,
        lon: 103.8519),
    City(
        isSelected: true,
        city: 'London',
        country: 'United Kingdom',
        isDefault: false,
        lat: 51.5073,
        lon: -0.1276),
    City(
        isSelected: true,
        city: 'Tokyo',
        country: 'Japan',
        isDefault: false,
        lat: 35.6828,
        lon: 139.7595),
    City(
        isSelected: false,
        city: 'Delhi',
        country: 'India',
        isDefault: false,
        lat: 28.6517,
        lon: 77.2219),
    City(
        isSelected: false,
        city: 'Beijing',
        country: 'China',
        isDefault: false,
        lat: 39.9057,
        lon: 116.3913),
    City(
        isSelected: false,
        city: 'Paris',
        country: 'France',
        isDefault: false,
        lat: 48.8589,
        lon: 2.32),
    City(
        isSelected: false,
        city: 'Rome',
        country: 'Italy',
        isDefault: false,
        lat: 41.8933,
        lon: 12.4829),
    City(
        isSelected: false,
        city: 'Lagos',
        country: 'Nigeria',
        isDefault: false,
        lat: 6.4551,
        lon: 3.3942),
    City(
        isSelected: false,
        city: 'Amsterdam',
        country: 'Netherlands',
        isDefault: false,
        lat: 52.3676,
        lon: 4.9041),
    City(
        isSelected: false,
        city: 'Barcelona',
        country: 'Spain',
        isDefault: false,
        lat: 41.3829,
        lon: 2.1774),
    City(
        isSelected: false,
        city: 'Miami',
        country: 'United States',
        isDefault: false,
        lat: 25.7742,
        lon: -80.1936),
    City(
        isSelected: false,
        city: 'Vienna',
        country: 'Austria',
        isDefault: false,
        lat: 48.2084,
        lon: 16.3725),
    City(
        isSelected: false,
        city: 'Berlin',
        country: 'Germany',
        isDefault: false,
        lat: 52.517,
        lon: 13.3889),
    City(
        isSelected: false,
        city: 'Toronto',
        country: 'Canada',
        isDefault: false,
        lat: 43.6535,
        lon: -79.3839),
    City(
        isSelected: false,
        city: 'Brussels',
        country: 'Belgium',
        isDefault: false,
        lat: 50.8466,
        lon: 4.3517),
    City(
        isSelected: false,
        city: 'Nairobi',
        country: 'Kenya',
        isDefault: false,
        lat: -1.2833,
        lon: 36.8167),
  ];

  // Kota bawaan (tampil pertama di beranda)
  static City get defaultCity =>
      citiesList.firstWhere((city) => city.isDefault);

  // Kota tersimpan: kota bawaan, lalu kota yang dipilih atau dicari pengguna
  static List<City> get savedCities {
    return [
      defaultCity,
      ...citiesList.where((city) => city.isSelected && !city.isDefault),
    ];
  }

  // Kota yang dipilih pengguna
  static List<City> getSelectedCities() {
    return citiesList.where((city) => city.isSelected).toList();
  }

  /// Memasukkan kota hasil pencarian ke daftar (tepat setelah kota bawaan).
  /// Jika kota yang sama sudah ada, kota yang sudah ada itu yang dikembalikan.
  static City register(City city) {
    for (final existing in citiesList) {
      if (existing.isSameAs(city)) {
        return existing;
      }
    }

    final defaultIndex = citiesList.indexWhere((c) => c.isDefault);
    citiesList.insert(defaultIndex + 1, city);

    return city;
  }
}
