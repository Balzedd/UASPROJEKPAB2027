import 'package:flutter/material.dart';

import 'models/city_storage.dart';
import 'ui/animations.dart';
import 'ui/get_started.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await CityStorage.load();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'SkyCast',
      scrollBehavior: SlowScrollBehavior(),
      home: GetStarted(),
      debugShowCheckedModeBanner: false,
    );
  }
}