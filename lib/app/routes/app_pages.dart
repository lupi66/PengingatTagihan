import 'package:get/get.dart';

import '../../views/daftar_tagihan.dart';
import '../../views/detail_tagihan.dart';
import '../../views/edit_akun.dart';
import '../../views/home.dart';
import '../../views/laporan_bulanan.dart';
import '../../views/login.dart';
import '../../views/lupa_sandi.dart';
import '../../views/notifikasi.dart';
import '../../views/onboarding.dart';
import '../../views/profil.dart';
import '../../views/register.dart';
import '../../views/riwayat_pembayaran.dart';
import '../../views/tambah_tagihan.dart';
import '../bindings/app_bindings.dart';
import '../middlewares/auth_middleware.dart';
import 'app_routes.dart';

/// Daftar halaman GetX: rute → halaman + binding + middleware.
class AppPages {
  AppPages._();

  static final _guest = [GuestMiddleware()];
  static final _auth = [AuthMiddleware()];

  // Tab bottom nav berpindah tanpa animasi geser.
  static const _tab = Transition.noTransition;

  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingPage(),
      middlewares: _guest,
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      binding: LoginBinding(),
      middlewares: _guest,
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
      binding: RegisterBinding(),
      middlewares: _guest,
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const LupaSandiPage(),
      binding: LupaSandiBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomePage(),
      binding: HomeBinding(),
      middlewares: _auth,
      transition: _tab,
    ),
    GetPage(
      name: AppRoutes.bills,
      page: () => const DaftarTagihanPage(),
      binding: BillsBinding(),
      middlewares: _auth,
      transition: _tab,
    ),
    GetPage(
      name: AppRoutes.reports,
      page: () => const LaporanBulananPage(),
      binding: LaporanBinding(),
      middlewares: _auth,
      transition: _tab,
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfilPage(),
      binding: ProfileBinding(),
      middlewares: _auth,
      transition: _tab,
    ),
    GetPage(
      name: AppRoutes.billDetail,
      page: () => const DetailTagihanPage(),
      binding: DetailTagihanBinding(),
      middlewares: _auth,
    ),
    GetPage(
      name: AppRoutes.addBill,
      page: () => const TambahTagihanPage(),
      binding: AddBillBinding(),
      middlewares: _auth,
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotifikasiPage(),
      binding: NotifikasiBinding(),
      middlewares: _auth,
    ),
    GetPage(
      name: AppRoutes.history,
      page: () => const RiwayatPembayaranPage(),
      binding: RiwayatBinding(),
      middlewares: _auth,
    ),
    GetPage(
      name: AppRoutes.editProfile,
      page: () => const EditAkunPage(),
      binding: EditAkunBinding(),
      middlewares: _auth,
    ),
  ];
}
