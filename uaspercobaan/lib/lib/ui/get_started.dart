import 'package:flutter/material.dart';
import 'package:projekuas_skycast/lib/ui/welcome.dart';
import 'package:projekuas_skycast/models/constants.dart';
import 'package:projekuas_skycast/ui/animations.dart';

class GetStarted extends StatelessWidget {
  const GetStarted({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Constants myConstants = Constants();

    Size size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        color: myConstants.primaryColor.withOpacity(.5),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Matahari muncul membesar dengan sedikit memantul,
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
                    distance: 8,
                    child: Image.asset('assets/get-started.png'),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const FadeSlideIn(
                index: 3,
                child: Text(
                  'SkyCast',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),

              const SizedBox(height: 6),

              const FadeSlideIn(
                index: 4,
                child: Text(
                  'Cuaca di seluruh dunia',
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
              ),

              const SizedBox(height: 30),

              FadeSlideIn(
                index: 6,
                offset: const Offset(0, 0.4),
                child: Pressable(
                  pressedScale: 0.93,
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      appRoute(const Welcome()),
                    );
                  },
                  child: Container(
                    height: 50,
                    width: size.width * 0.7,
                    decoration: BoxDecoration(
                      color: myConstants.primaryColor,
                      borderRadius: const BorderRadius.all(Radius.circular(10)),
                      boxShadow: [
                        BoxShadow(
                          color: myConstants.primaryColor.withOpacity(.4),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        'Get started',
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    ),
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