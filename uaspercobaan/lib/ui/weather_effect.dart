import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Jenis efek animasi pada kartu cuaca.
enum WeatherEffectType {
  none,
  clearDay,
  clearNight,
  clouds,
  rain,
  thunder,
  snow,
  mist,
}

/// Menentukan efek dari kode ikon OpenWeatherMap, misalnya "10d".
WeatherEffectType effectForIcon(String icon) {
  final isNight = icon.endsWith('n');
  final code = icon.length >= 2 ? icon.substring(0, 2) : '';

  switch (code) {
    case '01':
      return isNight ? WeatherEffectType.clearNight : WeatherEffectType.clearDay;
    case '02':
    case '03':
    case '04':
      return WeatherEffectType.clouds;
    case '09':
    case '10':
      return WeatherEffectType.rain;
    case '11':
      return WeatherEffectType.thunder;
    case '13':
      return WeatherEffectType.snow;
    case '50':
      return WeatherEffectType.mist;
    default:
      return WeatherEffectType.none;
  }
}

/// Efek animasi (hujan, petir, salju, awan, bintang, dan lainnya) yang
/// digambar di belakang isi kartu cuaca.
///
/// Letakkan di dalam Stack, di belakang isi kartu. Widget ini tidak
/// menerima sentuhan, dan animasinya berhenti jika pengguna mematikan
/// animasi di pengaturan perangkat.
class WeatherEffect extends StatefulWidget {
  final String icon;

  const WeatherEffect({Key? key, required this.icon}) : super(key: key);

  @override
  State<WeatherEffect> createState() => _WeatherEffectState();
}

class _WeatherEffectState extends State<WeatherEffect>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  // Waktu berjalan dalam detik; hanya painter yang menggambar ulang
  final ValueNotifier<double> _time = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();

    _ticker = createTicker((elapsed) {
      _time.value = elapsed.inMicroseconds / 1000000.0;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final reduceMotion = MediaQuery.of(context).disableAnimations;

    if (reduceMotion && _ticker.isActive) {
      _ticker.stop();
    } else if (!reduceMotion && !_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _EffectPainter(
            type: effectForIcon(widget.icon),
            time: _time,
          ),
        ),
      ),
    );
  }
}

// Partikel acak yang tetap (posisi awal dan kecepatan), dibuat sekali
class _Particle {
  final double x;
  final double phase;
  final double speed;
  final double size;

  const _Particle(this.x, this.phase, this.speed, this.size);
}

final List<_Particle> _particles = () {
  final random = math.Random(7);

  return List<_Particle>.generate(
    90,
    (_) => _Particle(
      random.nextDouble(),
      random.nextDouble(),
      random.nextDouble(),
      random.nextDouble(),
    ),
  );
}();

class _EffectPainter extends CustomPainter {
  final WeatherEffectType type;
  final ValueListenable<double> time;

  _EffectPainter({required this.type, required this.time})
      : super(repaint: time);

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;

    switch (type) {
      case WeatherEffectType.none:
        break;
      case WeatherEffectType.clearDay:
        _paintSun(canvas, size, t);
        break;
      case WeatherEffectType.clearNight:
        _paintNight(canvas, size, t);
        break;
      case WeatherEffectType.clouds:
        _paintClouds(canvas, size, t);
        break;
      case WeatherEffectType.rain:
        _paintSkyShade(canvas, size, 0.18);
        _paintRain(canvas, size, t, count: 55, slant: 0.22, opacity: 0.6);
        break;
      case WeatherEffectType.thunder:
        _paintSkyShade(canvas, size, 0.30);
        _paintRain(canvas, size, t, count: 85, slant: 0.35, opacity: 0.65);
        _paintLightning(canvas, size, t + 3.2);
        break;
      case WeatherEffectType.snow:
        _paintSnow(canvas, size, t);
        break;
      case WeatherEffectType.mist:
        _paintMist(canvas, size, t);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _EffectPainter oldDelegate) {
    return oldDelegate.type != type;
  }

  // Bayangan gelap di bagian atas, seperti lapisan awan hujan
  void _paintSkyShade(Canvas canvas, Size size, double darkness) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height * 0.6);

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.black.withOpacity(darkness),
          Colors.black.withOpacity(0),
        ],
      ).createShader(rect);

    canvas.drawRect(rect, paint);
  }

  // Tetesan hujan yang jatuh miring
  void _paintRain(
    Canvas canvas,
    Size size,
    double t, {
    required int count,
    required double slant,
    required double opacity,
  }) {
    final paint = Paint()
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < count; i++) {
      final p = _particles[i];

      final length = 12 + p.size * 14;
      final fall = (t * (0.7 + p.speed * 0.8) + p.phase) % 1.0;

      final y = fall * (size.height + length) - length;
      final startX = p.x * (size.width + slant * size.height);
      final x = startX - slant * y;

      paint.color = Colors.white.withOpacity(opacity * (0.45 + 0.55 * p.size));

      canvas.drawLine(
        Offset(x + slant * length, y - length),
        Offset(x, y),
        paint,
      );
    }
  }

  // Kilatan petir (dua kali berturut-turut tiap 6 detik) beserta cabangnya
  void _paintLightning(Canvas canvas, Size size, double t) {
    final cycle = t % 6.0;

    double intensity = 0;

    if (cycle < 0.12) {
      intensity = 1 - cycle / 0.12;
    } else if (cycle > 0.25 && cycle < 0.40) {
      intensity = 0.7 * (1 - (cycle - 0.25) / 0.15);
    }

    if (intensity <= 0) return;

    // Cahaya putih menyapu seluruh kartu
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.white.withOpacity(0.38 * intensity),
    );

    // Bentuk petir berbeda untuk setiap sambaran
    final random = math.Random((t / 6.0).floor() * 31 + 5);

    var x = size.width * (0.25 + random.nextDouble() * 0.5);
    var y = 0.0;

    final path = Path()..moveTo(x, y);

    const steps = 7;
    final stepY = size.height * 0.8 / steps;

    for (var i = 0; i < steps; i++) {
      x += (random.nextDouble() - 0.5) * 38;
      y += stepY;
      path.lineTo(x, y);
    }

    final glow = Paint()
      ..color = const Color(0xFFFFF6C2).withOpacity(0.5 * intensity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final core = Paint()
      ..color = Colors.white.withOpacity(intensity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, glow);
    canvas.drawPath(path, core);
  }

  // Butiran salju yang melayang pelan
  void _paintSnow(Canvas canvas, Size size, double t) {
    final paint = Paint();

    for (var i = 0; i < 45; i++) {
      final p = _particles[i];

      final fall = (t * (0.06 + p.speed * 0.12) + p.phase) % 1.0;
      final y = fall * (size.height + 8) - 4;
      final x = p.x * size.width + math.sin(t * 0.9 + p.phase * 6.283) * 10;

      paint.color = Colors.white.withOpacity(0.55 + 0.4 * p.size);

      canvas.drawCircle(Offset(x, y), 1.4 + p.size * 2.4, paint);
    }
  }

  // Awan tipis yang bergeser pelan
  void _paintClouds(Canvas canvas, Size size, double t) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.13)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    for (var i = 0; i < 4; i++) {
      final p = _particles[i];

      final r = 26 + p.size * 22;
      final travel = size.width + r * 5;

      final cx = ((t * (6 + p.speed * 8) + p.phase * travel) % travel) - r * 2.5;
      final cy = size.height * (0.14 + 0.2 * i);

      canvas.drawCircle(Offset(cx, cy), r, paint);
      canvas.drawCircle(Offset(cx + r * 0.9, cy + r * 0.15), r * 0.8, paint);
      canvas.drawCircle(Offset(cx - r * 0.9, cy + r * 0.2), r * 0.7, paint);
    }
  }

  // Cahaya matahari yang berdenyut dengan sinar berputar pelan
  void _paintSun(Canvas canvas, Size size, double t) {
    final center = Offset(size.width * 0.82, size.height * 0.22);
    const radius = 110.0;

    final pulse = 0.5 + 0.5 * math.sin(t * 1.2);

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFF1A8).withOpacity(0.38 + 0.12 * pulse),
          const Color(0x00FFF1A8),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, glow);

    final ray = Paint()
      ..color = Colors.white.withOpacity(0.16)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (var k = 0; k < 12; k++) {
      final angle = t * 0.18 + k * math.pi / 6;
      final dir = Offset(math.cos(angle), math.sin(angle));

      canvas.drawLine(
        center + dir * 46,
        center + dir * (70 + 8 * math.sin(t * 2 + k)),
        ray,
      );
    }
  }

  // Bintang berkelap-kelip dan cahaya bulan
  void _paintNight(Canvas canvas, Size size, double t) {
    final center = Offset(size.width * 0.82, size.height * 0.22);
    const radius = 90.0;

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFDDE6FF).withOpacity(0.22),
          const Color(0x00DDE6FF),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, glow);

    final paint = Paint();

    for (var i = 0; i < 32; i++) {
      final p = _particles[i];

      final twinkle =
          0.5 + 0.5 * math.sin(t * (1.0 + p.speed * 1.5) + p.phase * 6.283);

      paint.color = Colors.white.withOpacity(0.25 + 0.65 * twinkle);

      canvas.drawCircle(
        Offset(p.x * size.width, p.speed * size.height * 0.8),
        0.8 + p.size * 1.4,
        paint,
      );
    }
  }

  // Kabut tipis yang melayang ke kiri dan kanan
  void _paintMist(Canvas canvas, Size size, double t) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.14)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);

    for (var i = 0; i < 4; i++) {
      final y = size.height * (0.2 + 0.2 * i);
      final dx = math.sin(t * 0.25 + i * 1.7) * 50;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-60 + dx, y, size.width + 120, 26),
          const Radius.circular(13),
        ),
        paint,
      );
    }
  }
}
