import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Font sudah ada di folder google_fonts/, jadi tidak perlu diunduh.
  GoogleFonts.config.allowRuntimeFetching = false;
  try {
    if (DefaultFirebaseOptions.currentPlatform.apiKey.startsWith('ISI_')) {
      throw StateError('lib/firebase_options.dart masih berisi nilai contoh.');
    }
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    // Konfigurasi Firebase belum diisi → tampilkan petunjuk, jangan crash.
    runApp(FirebaseSetupErrorApp(error: '$e'));
    return;
  }
  FirebaseFirestore.instance.settings =
      const Settings(persistenceEnabled: true);
  await InitialBinding.init();
  runApp(const MoneyMateApp());
}

class MoneyMateApp extends StatelessWidget {
  const MoneyMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    final loggedIn = Get.find<AuthService>().isLoggedIn;
    return GetMaterialApp(
      title: 'MoneyMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Sesi tersimpan → langsung ke Home tanpa login ulang (PRD FR-05).
      initialRoute: loggedIn ? AppRoutes.home : AppRoutes.onboarding,
      getPages: AppPages.pages,
    );
  }
}

/// Layar petunjuk bila Firebase belum dikonfigurasi (lihat README).
class FirebaseSetupErrorApp extends StatelessWidget {
  const FirebaseSetupErrorApp({super.key, required this.error});

  final String error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 40),
                const SizedBox(height: 16),
                const Text('Firebase belum dikonfigurasi',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Jalankan `flutterfire configure` di folder proyek '
                    'lalu build ulang aplikasi. Langkah lengkap ada di README.'),
                const SizedBox(height: 16),
                Text(error, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
