import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:herhealth/firebase_options.dart';
import 'package:herhealth/patient/loginscreen.dart';
import 'package:herhealth/option.dart';

void main () async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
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
      theme: ThemeData(

        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: option(),
    );
  }
}

