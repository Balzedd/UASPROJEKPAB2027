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

  /// Ukuran huruf jam.
  final double fontSize;

  /// Jika true, jam dan selisih zona waktu ditampilkan sebaris.
  final bool inline;

  const CityClock({
    Key? key,
    this.timezoneOffset,
    this.fontSize = 24,
    this.inline = false,
  }) : super(key: key);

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
    final time = Text(
      DateFormat('HH:mm:ss').format(_cityTime),
      style: TextStyle(
        color: Colors.white,
        fontSize: widget.fontSize,
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );

    final label = Text(
      _offsetLabel,
      style: TextStyle(
        color: Colors.white70,
        fontSize: widget.inline ? widget.fontSize * 0.75 : 12,
      ),
    );

    if (widget.inline) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [time, const SizedBox(width: 6), label],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [time, const SizedBox(height: 2), label],
    );
  }
}
