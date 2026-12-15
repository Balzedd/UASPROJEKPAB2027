import 'dart:async';

import 'package:flutter/material.dart';
import 'package:projekuas_skycast/models/city.dart';
import 'package:projekuas_skycast/weather_service.dart';

/// Membuka pencarian kota di seluruh dunia.
///
/// Mengembalikan kota yang dipilih pengguna, atau null jika ditutup
/// tanpa memilih.
Future<City?> showCitySearch(BuildContext context) {
  return showModalBottomSheet<City>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: const Color(0xFF247F98),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => const _CitySearchSheet(),
  );
}

class _CitySearchSheet extends StatefulWidget {
  const _CitySearchSheet();

  @override
  State<_CitySearchSheet> createState() => _CitySearchSheetState();
}

class _CitySearchSheetState extends State<_CitySearchSheet> {

  final WeatherService _service = WeatherService();
  final TextEditingController _controller = TextEditingController();

  Timer? _debounce;
  int _requestId = 0;

  List<City> _results = [];
  bool _loading = false;
  String _message = 'Ketik nama kota di seluruh dunia,\n'
      'misalnya Tokyo, Paris, atau Palembang.';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  // Mencari otomatis setelah pengguna berhenti mengetik sebentar
  void _onChanged(String value) {
    _debounce?.cancel();

    final query = value.trim();

    if (query.length < 2) {
      _requestId++;

      setState(() {
        _results = [];
        _loading = false;
        _message = 'Ketik minimal 2 huruf.';
      });

      return;
    }

    _debounce = Timer(
      const Duration(milliseconds: 450),
      () => _search(query),
    );
  }

  Future<void> _search(String query) async {
    final id = ++_requestId;

    setState(() {
      _loading = true;
    });

    try {
      final results = await _service.searchCities(query);

      // Abaikan hasil lama jika pengguna sudah mengetik hal lain
      if (!mounted || id != _requestId) return;

      setState(() {
        _results = results;
        _loading = false;
        _message = results.isEmpty ? 'Kota "$query" tidak ditemukan.' : '';
      });
    } catch (e) {
      if (!mounted || id != _requestId) return;

      setState(() {
        _results = [];
        _loading = false;
        _message = e is WeatherException
            ? e.message
            : 'Gagal mencari kota. Coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final height = MediaQuery.of(context).size.height * 0.75;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            const SizedBox(height: 10),

            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white38,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _controller,
                autofocus: true,
                textInputAction: TextInputAction.search,
                style: const TextStyle(color: Colors.white),
                cursorColor: Colors.white,
                onChanged: _onChanged,
                onSubmitted: (value) {
                  _debounce?.cancel();

                  final query = value.trim();

                  if (query.length >= 2) {
                    _search(query);
                  }
                },
                decoration: InputDecoration(
                  hintText: 'Cari kota di seluruh dunia',
                  hintStyle: const TextStyle(color: Colors.white60),
                  prefixIcon: const Icon(Icons.search, color: Colors.white70),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.16),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            if (_loading)
              const LinearProgressIndicator(
                minHeight: 2,
                color: Colors.white,
                backgroundColor: Colors.white24,
              ),

            Expanded(
              child: _results.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          _message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: _results.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1, color: Colors.white24),
                      itemBuilder: (context, index) {
                        final city = _results[index];

                        return ListTile(
                          leading: const Icon(
                            Icons.location_city,
                            color: Colors.white,
                          ),
                          title: Text(
                            city.city,
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            city.subtitle,
                            style: const TextStyle(color: Colors.white70),
                          ),
                          onTap: () => Navigator.pop(context, city),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
