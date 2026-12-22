import 'package:get/get.dart';

/// Nama rute + helper navigasi (GetX).
class AppRoutes {
  AppRoutes._();

  // Auth & onboarding
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';

  // Tab utama (bottom nav)
  static const home = '/home';
  static const bills = '/bills';
  static const reports = '/reports';
  static const profile = '/profile';

  // Halaman dalam
  static const billDetail = '/bill-detail'; // arguments: String (id tagihan)
  static const addBill = '/add-bill'; // arguments: String? (id → mode ubah)
  static const notifications = '/notifications';
  static const history = '/history';
  static const editProfile = '/edit-profile';

  /// Buka halaman di atas halaman saat ini (bisa kembali).
  static Future<dynamic>? open(String route, {Object? arguments}) =>
      Get.toNamed(route, arguments: arguments);

  /// Ganti halaman saat ini (mis. Login ↔ Register).
  static Future<dynamic>? replace(String route, {Object? arguments}) =>
      Get.offNamed(route, arguments: arguments);

  /// Pindah tab bottom navigation (mengganti halaman saat ini).
  static void switchTab(String route) {
    if (Get.currentRoute == route) return;
    Get.offNamed(route);
  }

  /// Buka [route] dan hapus seluruh riwayat navigasi (setelah login/logout).
  static Future<dynamic>? offAll(String route) => Get.offAllNamed(route);

  /// Kembali ke halaman sebelumnya.
  static void back() => Get.back();
}
