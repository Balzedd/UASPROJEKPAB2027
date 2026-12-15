import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:projekuas_skycast/models/weather_theme.dart';
import 'package:projekuas_skycast/ui/animations.dart';
import 'package:projekuas_skycast/ui/home.dart';
import 'package:projekuas_skycast/ui/weather_effect.dart';
import 'package:projekuas_skycast/ui/weather_icon.dart';

class GetStarted extends StatelessWidget {
  const GetStarted({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Container(
          width: size.width,
          height: size.height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: skyColors('02d'),
            ),
          ),
          child: Stack(
            children: [
              // Awan tipis yang bergeser pelan di latar
              const Positioned.fill(child: WeatherEffect(icon: '02d')),

              SafeArea(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Ikon muncul membesar dengan sedikit memantul,
                      // lalu melayang naik-turun pelan
                      FadeSlideIn(
                        duration: const Duration(milliseconds: 800),
                        offset: const Offset(0, 0.08),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0.4, end: 1),
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.easeOutBack,
                          builder: (context, scale, child) {
                            return Transform.scale(scale: scale, child: child);
                          },
                          child: Floating(
                            distance: 10,
                            child: WeatherIcon3D(
                              icon: '02d',
                              size: size.width * 0.62,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      const FadeSlideIn(
                        index: 3,
                        child: Text(
                          'SkyCast',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                            shadows: [
                              Shadow(
                                color: Color(0x33000000),
                                blurRadius: 10,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      const FadeSlideIn(
                        index: 4,
                        child: Text(
                          'Cuaca di seluruh dunia',
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      ),

                      const SizedBox(height: 36),

                      FadeSlideIn(
                        index: 6,
                        offset: const Offset(0, 0.4),
                        child: Pressable(
                          pressedScale: 0.93,
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              appRoute(const Home()),
                            );
                          },
                          child: Container(
                            height: 54,
                            width: size.width * 0.7,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(27),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.18),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Get started',
                                  style: TextStyle(
                                    color: Color(0xFF1F7F95),
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(
                                  Icons.arrow_forward,
                                  color: Color(0xFF1F7F95),
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
