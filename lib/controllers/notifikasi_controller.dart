import 'package:get/get.dart';

import '../models/bill.dart';
import '../services/bill_repository.dart';
import '../services/settings_service.dart';
import 'bill_repo_listener.dart';

/// Pengingat aktif = tagihan belum lunas dengan pengingat menyala,
/// urut dari jatuh tempo terdekat.
class NotifikasiController extends GetxController with BillRepoListener {
  NotifikasiController({BillRepository? repository, SettingsService? settings})
      : repo = repository ?? Get.find<BillRepository>(),
        _settings = settings ?? Get.find<SettingsService>();

  @override
  final BillRepository repo;
  final SettingsService _settings;

  /// false jika pengguna mematikan pengingat otomatis di Profil.
  bool get remindersOn => _settings.autoReminder.value;

  List<Bill> get reminders => repo.bills
      .where((b) => !b.isPaid && b.reminderEnabled)
      .toList()
    ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
}
