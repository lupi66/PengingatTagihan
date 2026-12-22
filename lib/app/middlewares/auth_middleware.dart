import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../services/auth_service.dart';
import '../routes/app_routes.dart';

/// Halaman utama hanya bisa dibuka setelah login (aturan bisnis PRD no. 1).
class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthService>();
    return auth.isLoggedIn ? null : const RouteSettings(name: AppRoutes.login);
  }
}

/// Halaman tamu (onboarding, login, daftar) dilewati jika sudah login.
class GuestMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthService>();
    return auth.isLoggedIn ? const RouteSettings(name: AppRoutes.home) : null;
  }
}
