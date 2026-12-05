import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'pages/users_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  bool ready = false;
  try {
    // Android membaca konfigurasi native dari google-services.json.
    await Firebase.initializeApp();
    ready = true;
  } catch (error) {
    debugPrint('Firebase belum siap: $error');
  }
  runApp(MainApp(firebaseReady: ready));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, this.firebaseReady = false});
  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Modul 13 - Firebase',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4285F4)),
        scaffoldBackgroundColor: const Color(0xFFF5F6FC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5F6FC),
          surfaceTintColor: Colors.transparent,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Color(0xFF27334D),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFFAFBFF),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDCE1ED)),
          ),
          contentPadding: const EdgeInsets.all(16),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF46629B),
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: firebaseReady
          ? const UsersPage()
          : Scaffold(
              appBar: AppBar(title: const Text('Modul 13 - Firebase')),
              body: const Center(
                child: Padding(
                  padding: EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.cloud_outlined,
                        size: 64,
                        color: Color(0xFF4285F4),
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Hubungkan Firebase dulu',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Ikuti panduan di README, lalu jalankan ulang aplikasi di Android.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
