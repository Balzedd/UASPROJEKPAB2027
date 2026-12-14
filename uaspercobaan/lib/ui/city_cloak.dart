import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Jam real time (diperbarui tiap detik) menurut zona waktu kota.
///
/// Hanya widget ini yang digambar ulang setiap detik, sehingga halaman
/// beranda tidak ikut dimuat ulang.
class CityClock extends StatefulWidget {
  /// Selisih zona waktu kota dari UTC dalam detik (dari OpenWeatherMap).
  /// Jika null, yang ditampilkan adalah jam perangkat.
  final int? timezoneOffset;

  const CityClock({Key? key, this.timezoneOffset}) : super(key: key);

  @override
  State<CityClock> createState() => _CityClockState();
}

class _CityClockState extends State<CityClock> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _now = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Waktu di kota tersebut
  DateTime get _cityTime {
    final offset = widget.timezoneOffset;

    if (offset == null) return _now;

    return _now.toUtc().add(Duration(seconds: offset));
  }

  // Contoh: "UTC+7" atau "UTC+5:30"
  String get _offsetLabel {
    final offset = widget.timezoneOffset;

    if (offset == null) return 'Waktu perangkat';

    final sign = offset < 0 ? '-' : '+';
    final totalMinutes = offset.abs() ~/ 60;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;

    if (minutes == 0) return 'UTC$sign$hours';

    return 'UTC$sign$hours:${minutes.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          DateFormat('HH:mm:ss').format(_cityTime),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w600,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          _offsetLabel,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}