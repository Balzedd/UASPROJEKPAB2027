import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projekuas_skycast/ui/animations.dart';

void main() {
  testWidgets('Pressable memanggil onTap saat ditekan', (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Pressable(
              haptic: false,
              onTap: () => taps++,
              child: const SizedBox(
                width: 100,
                height: 50,
                child: Text('Tekan'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Tekan'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(taps, 1);
  });

  testWidgets('FadeSlideIn mulai transparan lalu menjadi terlihat',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FadeSlideIn(child: Text('Halo')),
      ),
    );

    final opacityFinder = find.descendant(
      of: find.byType(FadeSlideIn),
      matching: find.byType(AnimatedOpacity),
    );

    expect(tester.widget<AnimatedOpacity>(opacityFinder).opacity, 0);

    await tester.pumpAndSettle();

    expect(tester.widget<AnimatedOpacity>(opacityFinder).opacity, 1);
  });

  testWidgets('CountUp naik dari 0 sampai nilai akhir', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CountUp(
          value: 29,
          builder: (context, current) => Text('${current.round()}'),
        ),
      ),
    );

    expect(find.text('0'), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('29'), findsOneWidget);
  });

  testWidgets('appRoute dan riseRoute membuka layar tujuan', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    appRoute(const Scaffold(body: Text('Layar A'))),
                  ),
                  child: const Text('buka A'),
                ),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    riseRoute(const Scaffold(body: Text('Layar B'))),
                  ),
                  child: const Text('buka B'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('buka A'));
    await tester.pumpAndSettle();
    expect(find.text('Layar A'), findsOneWidget);

    Navigator.of(tester.element(find.text('Layar A'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('buka B'));
    await tester.pumpAndSettle();
    expect(find.text('Layar B'), findsOneWidget);
  });
}
