import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'features/auth/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Tablet/iPad: shortest side >= 600
  final display =
      WidgetsBinding.instance.platformDispatcher.views.first.display;
  final bool isTablet =
      display.size.shortestSide / display.devicePixelRatio >= 600;

  await SystemChrome.setPreferredOrientations(
    isTablet ? DeviceOrientation.values : const [DeviceOrientation.portraitUp],
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: const SplashScreen(),
    );
  }
}
