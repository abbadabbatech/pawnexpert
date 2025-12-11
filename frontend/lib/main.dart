import 'package:flutter/material.dart';
import 'home_page.dart';
import 'login_page.dart';
import 'splash_page.dart'; // Added
import 'package:camera/camera.dart';

List<CameraDescription> cameras = [];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    cameras = await availableCameras();
  } catch (e) {
    debugPrint('Error initializing cameras: $e');
  }
  runApp(const PawnShopApp());
}

class PawnShopApp extends StatelessWidget {
  const PawnShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PawnExpert Manager',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1), // Darker Blue (900)
          brightness: Brightness.light, 
          primary: const Color(0xFF0D47A1), 
        ),
        primaryColor: const Color(0xFF0D47A1), 
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF0D47A1),
          elevation: 1, 
          iconTheme: IconThemeData(color: Color(0xFF0D47A1)),
        ),
        useMaterial3: true,
      ),
      home: const SplashPage(), // Changed from LoginPage
    );
  }
}
