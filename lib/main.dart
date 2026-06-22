import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/toko_provider.dart';
import 'providers/favorit_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';

import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Fungsi entri utama aplikasi. Menginisialisasi binding dan menyiapkan SQLite untuk platform desktop.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Mengonfigurasi FFI database SQLite jika aplikasi berjalan di sistem operasi desktop
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  
  runApp(const MyApp());
}

/// Root widget utama aplikasi yang mengonfigurasi routing, state providers, dan tema global.
class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // Mendaftarkan state management providers secara global
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TokoProvider()),
        ChangeNotifierProvider(create: (_) => FavoritProvider()),
      ],
      child: MaterialApp(
        title: 'BakeMap Jember',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFFAF6F0),
          // Skema warna minimalis premium bertema roti/kue
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF3E2723),
            primary: const Color(0xFF3E2723),
            secondary: const Color(0xFFD4A373),
            background: const Color(0xFFFAF6F0),
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            backgroundColor: Color(0xFFFAF6F0),
            foregroundColor: Color(0xFF3E2723),
            elevation: 0,
            iconTheme: IconThemeData(color: Color(0xFF3E2723)),
          ),
          fontFamily: 'Roboto',
        ),
        home: const InitializerWidget(),
      ),
    );
  }
}

/// Widget perantara untuk menentukan rute halaman awal berdasarkan status sesi login pengguna.
class InitializerWidget extends StatefulWidget {
  const InitializerWidget({Key? key}) : super(key: key);

  @override
  State<InitializerWidget> createState() => _InitializerWidgetState();
}

class _InitializerWidgetState extends State<InitializerWidget> {
  @override
  void initState() {
    super.initState();
    // Memeriksa status login saat widget pertama kali dimuat
    _checkLogin();
  }

  /// Memeriksa memori sesi login dan mengarahkan navigasi halaman yang tepat.
  void _checkLogin() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    // Membaca status login pengguna dari penyimpanan lokal
    await authProvider.checkLoginStatus();
    
    if (!mounted) return;

    // Mengarahkan navigasi ke Dashboard atau Login tergantung ketersediaan data pengguna
    if (authProvider.currentUser != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DashboardScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tampilan loading indikator bulat di tengah layar saat memvalidasi sesi login
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3E2723)),
        ),
      ),
    );
  }
}
