import 'package:get/get.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/bill_repository.dart';
import '../services/settings_service.dart';
import 'bill_repo_listener.dart';

/// State Profil: data akun, pengaturan pengingat, logout.
class ProfileController extends GetxController with BillRepoListener {
  ProfileController({
    AuthService? auth,
    SettingsService? settings,
    BillRepository? repository,
  })  : _auth = auth ?? Get.find<AuthService>(),
        _settings = settings ?? Get.find<SettingsService>(),
        repo = repository ?? Get.find<BillRepository>();

  static const String appVersion = '1.0.0 (Android)';

  final AuthService _auth;
  final SettingsService _settings;
  @override
  final BillRepository repo;

  bool _loggingOut = false;
  Worker? _userWorker;

  AppUser get user =>
      _auth.user.value ?? const AppUser(uid: '-', name: '', email: '');
  String get displayName => user.name.isEmpty ? user.firstName : user.name;
  bool get autoReminder => _settings.autoReminder.value;
  bool get morningSummary => _settings.morningSummary.value;
  bool get loggingOut => _loggingOut;
  String get activeBillsLabel => '${repo.unpaid.length} tagihan belum lunas';

  /// uid dipendekkan agar muat di satu baris.
  String get shortUserId {
    final id = user.uid;
    return id.length <= 12 ? id : '${id.substring(0, 12)}…';
  }

  @override
  void onInit() {
    super.onInit();
    // Nama berubah di halaman Edit akun → tampilan Profil ikut diperbarui.
    _userWorker = ever(_auth.user, (_) => update());
  }

  Future<void> setAutoReminder(bool v) async {
    await _settings.setAutoReminder(v);
    update();
  }

  Future<void> setMorningSummary(bool v) async {
    await _settings.setMorningSummary(v);
    update();
  }

  Future<void> logout() async {
    _loggingOut = true;
    update();
    try {
      await _auth.logout();
    } finally {
      _loggingOut = false;
      update();
    }
  }

  @override
  void onClose() {
    _userWorker?.dispose();
    super.onClose();
  }
}
