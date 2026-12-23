import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/physics.dart';

// ---------------------------------------------------------------------------
// Perpindahan antar layar
// ---------------------------------------------------------------------------

/// Perpindahan layar biasa: layar baru meluncur masuk dari kanan sambil
/// memudar, dan layar di bawahnya bergeser sedikit ke kiri (efek paralaks).
Route<T> appRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 450),
    reverseTransitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final enter = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );

      final cover = CurvedAnimation(
        parent: secondaryAnimation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );

      return SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.1, 0),
        ).animate(cover),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.12, 0),
            end: Offset.zero,
          ).animate(enter),
          child: FadeTransition(opacity: enter, child: child),
        ),
      );
    },
  );
}

/// Perpindahan layar "naik": layar baru muncul dari bawah sambil memudar,
/// dan layar di bawahnya mengecil sedikit. Cocok untuk halaman detail.
Route<T> riseRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 500),
    reverseTransitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final enter = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );

      final cover = CurvedAnimation(
        parent: secondaryAnimation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );

      return ScaleTransition(
        scale: Tween<double>(begin: 1, end: 0.96).animate(cover),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.12),
            end: Offset.zero,
          ).animate(enter),
          child: FadeTransition(opacity: enter, child: child),
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// Efek saat ditekan
// ---------------------------------------------------------------------------

/// Membungkus widget apa pun agar "tenggelam" sedikit saat ditekan
/// (mengecil dan agak memudar), lalu kembali saat dilepas.
/// Ada getaran halus di HP yang mendukung.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool haptic;

  const Pressable({
    Key? key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.95,
    this.haptic = true,
  }) : super(key: key);

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (mounted && _pressed != value) {
      setState(() {
        _pressed = value;
      });
    }
  }

  // Ditahan sebentar supaya ketukan cepat tetap terlihat efeknya
  void _release() {
    Future.delayed(const Duration(milliseconds: 90), () => _setPressed(false));
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _release(),
      onTapCancel: _release,
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptic) {
                HapticFeedback.selectionClick();
              }

              widget.onTap!();
            },
      child: AnimatedScale(
        scale: _pressed && !reduceMotion ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: _pressed ? 0.88 : 1.0,
          duration: const Duration(milliseconds: 110),
          child: widget.child,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Animasi muncul
// ---------------------------------------------------------------------------

/// Memunculkan [child] dengan memudar dan bergeser sedikit.
///
/// [index] mengatur jeda (makin besar makin lambat) sehingga beberapa
/// widget bisa muncul berurutan. Jeda dibatasi agar item di urutan jauh
/// tidak menunggu terlalu lama.
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final int index;
  final Offset offset;
  final Duration duration;

  const FadeSlideIn({
    Key? key,
    required this.child,
    this.index = 0,
    this.offset = const Offset(0, 0.12),
    this.duration = const Duration(milliseconds: 500),
  }) : super(key: key);

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn> {
  bool _visible = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    final delay = Duration(milliseconds: math.min(widget.index, 8) * 70);

    _timer = Timer(delay, () {
      if (mounted) {
        setState(() {
          _visible = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final duration = reduceMotion ? Duration.zero : widget.duration;

    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: duration,
      curve: Curves.easeOut,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : widget.offset,
        duration: duration,
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Animasi terus-menerus
// ---------------------------------------------------------------------------

/// Membuat [child] melayang naik-turun pelan terus-menerus.
class Floating extends StatefulWidget {
  final Widget child;
  final double distance;
  final Duration duration;

  const Floating({
    Key? key,
    required this.child,
    this.distance = 6,
    this.duration = const Duration(milliseconds: 2400),
  }) : super(key: key);

  @override
  State<Floating> createState() => _FloatingState();
}

class _FloatingState extends State<Floating>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curve;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: widget.duration);

    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Berhenti jika pengguna mematikan animasi di pengaturan perangkat
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    if (reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, (_curve.value - 0.5) * 2 * widget.distance),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

// ---------------------------------------------------------------------------
// Angka berhitung naik
// ---------------------------------------------------------------------------

/// Menghitung naik dari 0 sampai [value], lalu memanggil [builder] dengan
/// angka yang sedang berjalan. Jika [value] berubah, angka bergerak dari
/// nilai terakhir menuju nilai yang baru.
class CountUp extends StatelessWidget {
  final double value;
  final Duration duration;
  final Widget Function(BuildContext context, double current) builder;

  const CountUp({
    Key? key,
    required this.value,
    required this.builder,
    this.duration = const Duration(milliseconds: 900),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: reduceMotion ? Duration.zero : duration,
      curve: Curves.easeOutCubic,
      builder: (context, current, child) => builder(context, current),
    );
  }
}
// ---------------------------------------------------------------------------
// Scroll pelan
// ---------------------------------------------------------------------------

/// Membuat scroll lebih lambat dan halus.
///
/// [dragFactor] mengatur seberapa jauh isi bergerak mengikuti jari
/// (1 = normal, 0.5 = setengahnya). [flingFactor] mengatur seberapa jauh
/// isi meluncur setelah jari dilepas (1 = normal, 0.5 = laju awal setengahnya).
/// Makin kecil angkanya, makin pelan.
class SlowScrollPhysics extends ClampingScrollPhysics {
  final double dragFactor;
  final double flingFactor;

  const SlowScrollPhysics({
    ScrollPhysics? parent,
    this.dragFactor = 0.6,
    this.flingFactor = 0.5,
  }) : super(parent: parent);

  @override
  SlowScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return SlowScrollPhysics(
      parent: buildParent(ancestor),
      dragFactor: dragFactor,
      flingFactor: flingFactor,
    );
  }

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    return super.applyPhysicsToUserOffset(position, offset) * dragFactor;
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    return super.createBallisticSimulation(position, velocity * flingFactor);
  }
}

/// Memasang [SlowScrollPhysics] ke seluruh daftar di aplikasi sekaligus.
class SlowScrollBehavior extends MaterialScrollBehavior {
  const SlowScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const SlowScrollPhysics();
  }
}
