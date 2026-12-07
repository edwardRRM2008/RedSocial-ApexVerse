import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:redsocial/screens/login_screen.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ApexVerse',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: Color.fromARGB(255, 92, 84, 79),
          onPrimary: Colors.white,
          surface: Color(0xFFF5F5F7),
          onSurface: Color(0xFF0B0B0F),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F5F7),
        fontFamily: 'Roboto',
      ),
      home: const LoginScreen(),
    );
  }
}
