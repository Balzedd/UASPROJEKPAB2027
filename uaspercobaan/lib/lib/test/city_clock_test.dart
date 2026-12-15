import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projekuas_skycast/ui/city_clock.dart';

void main() {
  testWidgets('jam menampilkan selisih zona waktu kota', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: CityClock(timezoneOffset: 25200)),
      ),
    );

    expect(find.text('UTC+7'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: CityClock(timezoneOffset: 19800)),
      ),
    );

    expect(find.text('UTC+5:30'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: CityClock(timezoneOffset: -18000)),
      ),
    );

    expect(find.text('UTC-5'), findsOneWidget);
  });
}
