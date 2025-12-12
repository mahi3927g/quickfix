import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// 🔹 Import wrapper instead of going directly to role selection
import 'screens/auth_splash_wrapper.dart';

void main() async {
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

      // 🔥 Start app with Smart Auto-Login Screen
      home: const AuthSplashWrapper(),

      theme: ThemeData(
        useMaterial3: true,
        fontFamily: "Roboto",
      ),
    );
  }
}