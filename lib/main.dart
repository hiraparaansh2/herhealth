import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:herhealth/firebase_options.dart';
import 'package:herhealth/option.dart';
import 'package:herhealth/services/api_service.dart';

void main () async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase must be started exactly once. On Android the native side may already have
  // started it (from google-services.json), and a hot restart runs main() again. A second
  // start is the "[core/duplicate-app]" error, so an existing app is simply reused.
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    }
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') rethrow;
  }
  await ApiService.init(); // loads the saved server address
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HerHealth',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF8F9FA), // Professional light background
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        
        // STANDARD REGULAR FONT: Clean and professional, smaller default sizes
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: Colors.black87),
          bodyMedium: TextStyle(fontSize: 13, fontWeight: FontWeight.normal, color: Colors.black87),
          titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0.5,
          iconTheme: IconThemeData(color: Colors.black87),
          titleTextStyle: TextStyle(
            fontSize: 18, // Reduced from 20
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        
        // Globally style all ElevatedButtons to look modern but slightly smaller
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 14), // Reduced padding
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600), // Reduced from 16
          ),
        ),
      ),
      home: const option(),
    );
  }
}

