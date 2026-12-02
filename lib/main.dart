import 'package:flutter/material.dart';
import 'pages/auth/login_page.dart';
import 'pages/splash_page.dart';
import 'services/auth_service.dart';

// Kunci navigator global: dipakai untuk membuka halaman Masuk dari luar
// widget (mis. saat sesi login tidak bisa dipulihkan lagi).
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void main() {
  AuthService.instance.onSessionExpired = () {
    appNavigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) =>
        const LoginPage(notice: 'Sesimu berakhir. Silakan masuk lagi.'),
      ),
          (route) => false,
    );
  };
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PadelBook',
      navigatorKey: appNavigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.pink,
        scaffoldBackgroundColor: Colors.grey.shade100,
        fontFamily: 'Roboto',
      ),
      // Batasi skala font sistem (0.9x - 1.3x) supaya layout tidak pecah di HP
      // yang ukuran fontnya diperbesar sangat besar lewat pengaturan sistem.
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(
              minScaleFactor: 0.9,
              maxScaleFactor: 1.3,
            ),
          ),
          child: child!,
        );
      },
      home: const SplashPage(),
    );
  }
}