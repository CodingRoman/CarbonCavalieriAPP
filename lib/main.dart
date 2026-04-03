import 'package:flutter/material.dart';
import 'splash_screen.dart';
import 'vehicle_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await VehicleService.loadBrand();
  runApp(const SplashScreenApp());
}

class SplashScreenApp extends StatelessWidget {
  const SplashScreenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RC Carbon Cavalieri',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.black,
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const SplashScreen(),
    );
  }
}