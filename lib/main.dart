import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyAvhio2otQ2m3gPFb2034k8dpF6ejyMNok",
        authDomain: "weatherly-89b45.firebaseapp.com",
        projectId: "weatherly-89b45",
        storageBucket: "weatherly-89b45.firebasestorage.app",
        messagingSenderId: "32059277292",
        appId: "1:32059277292:web:81472cec2c16b7c5f58ac9",
        measurementId: "G-SPXD0RCNBR",
        databaseURL: "https://weatherly-89b45-default-rtdb.asia-southeast1.firebasedatabase.app",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  runApp(const WeatherlyApp());
}

class WeatherlyApp extends StatelessWidget {
  const WeatherlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Weatherly',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: const SplashScreen(),
    );
  }
}