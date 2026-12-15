import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:projekuas_skycast/models/city.dart';
import 'package:projekuas_skycast/models/weather_theme.dart';
import 'package:projekuas_skycast/ui/animations.dart';
import 'package:projekuas_skycast/ui/city_search.dart';
import 'package:projekuas_skycast/ui/weather_icon.dart';
import 'package:projekuas_skycast/weather_service.dart';

// Ringkasan cuaca satu kota untuk kartu di daftar
class _Brief {
  final double temp;
  final String description;
  final String icon;

  const _Brief(this.temp, this.description, this.icon);
}

/// Daftar kota tersimpan beserta cuacanya. Mengetuk sebuah kota
/// mengembalikannya ke beranda (lewat Navigator.pop).
class CitiesPage extends StatefulWidget {
  /// Kota yang sedang tampil di beranda (diberi tanda pin).
  final City current;

  const CitiesPage({Key? key, required this.current}) : super(key: key);

  @override
  State<CitiesPage> createState() => _CitiesPageState();
}

class _CitiesPageState extends State<CitiesPage> {
  final WeatherService _service = WeatherService();

  final Map<City, _Brief> _briefs = {};
  final Set<City> _failed = {};

  @override
  void initState() {
    super.initState();

    for (final city in City.savedCities) {
      _load(city);
    }
  }

  Future<void> _load(City city) async {
    try {
      final json = await _service.getCurrent(city);

      final main = json['main'];
      final weatherList = json['weather'];

      final temp = main is Map && main['temp'] is num
          ? (main['temp'] as num).toDouble()
          : 0.0;

      final weather = weatherList is List && weatherList.isNotEmpty
          ? weatherList[0]
          : null;

      final description =
          weather is Map ? weather['description']?.toString() ?? '' : '';
      final icon = weather is Map ? weather['icon']?.toString() ?? '01d' : '01d';

      if (!mounted) return;

      setState(() {
        _failed.remove(city);
        _briefs[city] = _Brief(temp, description, icon);
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _failed.add(city);
      });
    }
  }

  // Mencari kota di seluruh dunia lalu menyimpannya ke daftar
  Future<void> _searchCity() async {
    final picked = await showCitySearch(context);

    if (picked == null || !mounted) return;

    final city = City.register(picked);
    city.isSelected = true;

    setState(() {});

    _load(city);
  }

  @override
  Widget build(BuildContext context) {
    final cities = City.savedCities;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: skyColors('02d'),
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Judul dan tombol kembali
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Kembali',
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 4),
                      const Expanded(
                        child: Text(
                          'Weather in other cities',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Kolom pencarian kota seluruh dunia
                FadeSlideIn(
                  offset: const Offset(0, -0.3),
                  child: Pressable(
                    onTap: _searchCity,
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(26),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.45)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.search, color: Colors.white70),
                          SizedBox(width: 10),
                          Text(
                            'Search for a city',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: cities.length,
                    itemBuilder: (context, index) {
                      return _cityItem(cities[index], index);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cityItem(City city, int index) {
    final tile = FadeSlideIn(
      index: index,
      child: Pressable(
        onTap: () => Navigator.pop(context, city),
        child: _card(city),
      ),
    );

    // Kota bawaan tidak bisa dihapus; kota lain bisa digeser ke kiri
    if (city.isDefault) return tile;

    return Dismissible(
      key: ObjectKey(city),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.only(right: 24),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: const Color(0xFFE05A5A),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
      ),
      onDismissed: (_) {
        setState(() {
          city.isSelected = false;
          _briefs.remove(city);
          _failed.remove(city);
        });
      },
      child: tile,
    );
  }

  Widget _card(City city) {
    final brief = _briefs[city];
    final failed = _failed.contains(city);
    final isCurrent = identical(city, widget.current);

    final String status;

    if (brief != null) {
      status = capitalize(brief.description);
    } else if (failed) {
      status = 'Tidak tersedia';
    } else {
      status = 'Memuat...';
    }

    return Container(
      height: 116,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: cardColors(brief?.icon ?? '02d'),
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.14),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  brief == null ? '--°C' : '${brief.temp.round()}°C',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    height: 1.1,
                  ),
                ),
                Text(
                  status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        city.city,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (isCurrent) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.location_on,
                          color: Colors.white, size: 18),
                    ],
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            width: 86,
            height: 86,
            child: brief == null
                ? null
                : Floating(
                    distance: 3,
                    child: WeatherIcon3D(icon: brief.icon, size: 86),
                  ),
          ),
        ],
      ),
    );
  }
}
