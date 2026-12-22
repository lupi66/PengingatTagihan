import 'package:get/get.dart';

import '../../controllers/add_bill_controller.dart';
import '../../controllers/bills_controller.dart';
import '../../controllers/detail_tagihan_controller.dart';
import '../../controllers/edit_akun_controller.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/laporan_controller.dart';
import '../../controllers/login_controller.dart';
import '../../controllers/lupa_sandi_controller.dart';
import '../../controllers/notifikasi_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../controllers/register_controller.dart';
import '../../controllers/riwayat_controller.dart';

// Satu binding per halaman: controller dibuat saat rute dibuka dan dibuang
// otomatis saat halaman ditutup.

class LoginBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(LoginController.new);
}

class RegisterBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(RegisterController.new);
}

class LupaSandiBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(LupaSandiController.new);
}

class HomeBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(HomeController.new);
}

class BillsBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(BillsController.new);
}

class LaporanBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(LaporanController.new);
}

class ProfileBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(ProfileController.new);
}

class EditAkunBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(EditAkunController.new);
}

class DetailTagihanBinding extends Bindings {
  @override
  void dependencies() {
    final args = Get.arguments;
    Get.lazyPut(() => DetailTagihanController(billId: args is String ? args : ''));
  }
}

class AddBillBinding extends Bindings {
  @override
  void dependencies() {
    final args = Get.arguments;
    Get.lazyPut(() => AddBillController(editId: args is String ? args : null));
  }
}

class NotifikasiBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(NotifikasiController.new);
}

class RiwayatBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(RiwayatController.new);
}
