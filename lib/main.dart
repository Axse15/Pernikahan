import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'intro_page.dart';
import 'admin/admin_dashboard.dart';
import 'admin/admin_login_page.dart';
import 'package:intl/date_symbol_data_local.dart'; 


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Inisialisasi Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // ✅ Inisialisasi Locale Indonesia (wajib agar intl tidak error)
  await initializeDateFormatting('id_ID', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Undangan Pernikahan',
      theme: ThemeData(
        primarySwatch: Colors.pink,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.pinkAccent,
          foregroundColor: Colors.white,
        ),
      ),

      // ✅ Halaman pertama aplikasi
      home: const IntroPage(),

      // ✅ Routing ke halaman admin
      routes: {
        '/admin-login': (context) => const AdminLoginPage(),
        '/admin-dashboard': (context) => const AdminDashboard(),
      },
    );
  }
} 