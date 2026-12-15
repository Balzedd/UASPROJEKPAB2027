import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Ikon cuaca bergaya 3D yang digambar dengan kode (tanpa file gambar),
/// berdasarkan kode ikon OpenWeatherMap seperti "01d" atau "10n".
class WeatherIcon3D extends StatelessWidget {
  final String icon;
  final double size;

  const WeatherIcon3D({Key? key, required this.icon, this.size = 100})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _IconPainter(icon)),
    );
  }
}

// Tiga warna awan: terang (sorotan), tengah, dan gelap (bayangan)
class _CloudTone {
  final Color light;
  final Color mid;
  final Color dark;

  const _CloudTone(this.light, this.mid, this.dark);
}

const _white = _CloudTone(
  Color(0xFFFFFFFF),
  Color(0xFFEFF5FB),
  Color(0xFFB4CCE3),
);

const _grey = _CloudTone(
  Color(0xFFE9EFF6),
  Color(0xFFB7C5D6),
  Color(0xFF7D90A8),
);

const _storm = _CloudTone(
  Color(0xFFC6D0DC),
  Color(0xFF8A99AE),
  Color(0xFF55657C),
);

class _IconPainter extends CustomPainter {
  final String icon;

  _IconPainter(this.icon);

  @override
  void paint(Canvas canvas, Size size) {
    // Semua gambar memakai ruang 100 x 100
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);

    final isNight = icon.endsWith('n');
    final code = icon.length >= 2 ? icon.substring(0, 2) : '';

    switch (code) {
      case '01':
        if (isNight) {
          _moon(canvas, 50, 50, 25);
        } else {
          _sun(canvas, 50, 50, 24);
        }
        break;

      case '02':
        if (isNight) {
          _moon(canvas, 62, 34, 17);
        } else {
          _sun(canvas, 62, 34, 19);
        }
        _cloud(canvas, 44, 60, 0.95, _white);
        break;

      case '03':
        _cloud(canvas, 50, 52, 1.1, _white);
        break;

      case '04':
        _cloud(canvas, 62, 38, 0.8, _grey);
        _cloud(canvas, 42, 58, 1.0, _white);
        break;

      case '09':
        _cloud(canvas, 50, 38, 1.0, _grey);
        _drops(canvas, 50, 66);
        break;

      case '10':
        if (!isNight) {
          _sun(canvas, 70, 22, 13);
        }
        _cloud(canvas, 48, 40, 1.0, _grey);
        _drops(canvas, 48, 68);
        break;

      case '11':
        _cloud(canvas, 50, 36, 1.0, _storm);
        _bolt(canvas, 50, 56);
        break;

      case '13':
        _cloud(canvas, 50, 36, 1.0, _white);
        _snow(canvas);
        break;

      case '50':
        _mist(canvas);
        break;

      default:
        _cloud(canvas, 50, 52, 1.1, _white);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _IconPainter oldDelegate) {
    return oldDelegate.icon != icon;
  }

  // Awan dari beberapa bola dengan kilau di kiri atas, supaya tampak 3D
  void _cloud(Canvas canvas, double cx, double cy, double s, _CloudTone tone) {
    // Bayangan lembut di bawah awan
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + 25 * s),
        width: 60 * s,
        height: 8 * s,
      ),
      Paint()
        ..color = const Color(0x26000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Alas awan
    final base = RRect.fromRectAndRadius(
      Rect.fromLTRB(cx - 31 * s, cy + 4 * s, cx + 31 * s, cy + 22 * s),
      Radius.circular(9 * s),
    );

    canvas.drawRRect(
      base,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tone.mid, tone.dark],
        ).createShader(base.outerRect),
    );

    void puff(double dx, double dy, double radius) {
      final center = Offset(cx + dx * s, cy + dy * s);
      final r = radius * s;

      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.45),
            radius: 1.0,
            colors: [tone.light, tone.mid, tone.dark],
            stops: const [0.0, 0.55, 1.0],
          ).createShader(Rect.fromCircle(center: center, radius: r)),
      );
    }

    puff(-19, 8, 13);
    puff(18, 8, 14);
    puff(-3, -2, 19);
  }

  void _sun(Canvas canvas, double cx, double cy, double r) {
    final center = Offset(cx, cy);

    // Cahaya di sekeliling
    canvas.drawCircle(
      center,
      r * 1.9,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x66FFE27A), Color(0x00FFE27A)],
        ).createShader(Rect.fromCircle(center: center, radius: r * 1.9)),
    );

    // Sinar
    final ray = Paint()
      ..color = const Color(0xFFFFC93C)
      ..strokeWidth = r * 0.2
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4 + math.pi / 8;
      final dir = Offset(math.cos(angle), math.sin(angle));

      canvas.drawLine(center + dir * (r * 1.32), center + dir * (r * 1.62), ray);
    }

    // Badan matahari
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.4),
          radius: 1.0,
          colors: [Color(0xFFFFF6B0), Color(0xFFFFCB2E), Color(0xFFFF9A1F)],
          stops: [0.0, 0.6, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
  }

  void _moon(Canvas canvas, double cx, double cy, double r) {
    final center = Offset(cx, cy);

    canvas.drawCircle(
      center,
      r * 1.8,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x44DDE6FF), Color(0x00DDE6FF)],
        ).createShader(Rect.fromCircle(center: center, radius: r * 1.8)),
    );

    final body = Path()..addOval(Rect.fromCircle(center: center, radius: r));

    final cut = Path()
      ..addOval(
        Rect.fromCircle(
          center: center + Offset(r * 0.55, -r * 0.35),
          radius: r * 0.85,
        ),
      );

    final crescent = Path.combine(PathOperation.difference, body, cut);

    canvas.drawPath(
      crescent,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF4C2), Color(0xFFE9C46A)],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );

    final star = Paint()..color = Colors.white.withOpacity(0.9);

    canvas.drawCircle(Offset(cx + r * 1.1, cy - r * 0.9), 1.6, star);
    canvas.drawCircle(Offset(cx + r * 0.7, cy + r * 1.0), 1.1, star);
    canvas.drawCircle(Offset(cx - r * 1.2, cy - r * 0.6), 1.2, star);
  }

  // Tetesan hujan miring di bawah awan
  void _drops(Canvas canvas, double cx, double y) {
    final paint = Paint()
      ..color = const Color(0xFF4FB6F5)
      ..strokeWidth = 4.6
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 4; i++) {
      final x = cx - 21 + i * 14.0;
      final top = y + (i.isOdd ? 6.0 : 0.0);

      canvas.drawLine(Offset(x, top), Offset(x - 3, top + 10), paint);
    }
  }

  void _bolt(Canvas canvas, double cx, double y) {
    final path = Path()
      ..moveTo(cx + 4, y)
      ..lineTo(cx - 9, y + 18)
      ..lineTo(cx - 1, y + 18)
      ..lineTo(cx - 7, y + 36)
      ..lineTo(cx + 13, y + 12)
      ..lineTo(cx + 3, y + 12)
      ..lineTo(cx + 10, y)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF08A), Color(0xFFFFA51F)],
        ).createShader(Rect.fromLTWH(cx - 10, y, 24, 36)),
    );
  }

  void _snow(Canvas canvas) {
    final paint = Paint()..color = Colors.white;

    const dots = [
      Offset(32, 72),
      Offset(46, 80),
      Offset(60, 72),
      Offset(72, 82),
      Offset(39, 90),
      Offset(55, 92),
    ];

    for (final dot in dots) {
      canvas.drawCircle(dot, 3.0, paint);
    }
  }

  void _mist(Canvas canvas) {
    final paint = Paint()..color = Colors.white.withOpacity(0.85);

    const rows = [
      [22.0, 56.0],
      [14.0, 72.0],
      [26.0, 52.0],
      [18.0, 64.0],
    ];

    for (var i = 0; i < rows.length; i++) {
      final left = rows[i][0];
      final width = rows[i][1];

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, 26.0 + i * 15, width, 7),
          const Radius.circular(3.5),
        ),
        paint,
      );
    }
  }
}
