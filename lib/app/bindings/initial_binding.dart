import 'package:get/get.dart';

import '../../services/auth_service.dart';
import '../../services/bill_repository.dart';
import '../../services/data/firestore_bill_source.dart';
import '../../services/data/sqlite_bill_source.dart';
import '../../services/notification_service.dart';
import '../../services/settings_service.dart';

/// Mendaftarkan service global (permanen) sebelum aplikasi tampil.
class InitialBinding {
  InitialBinding._();

  static Future<void> init() async {
    final settings = await Get.putAsync(() => SettingsService().init());
    final notif = await Get.putAsync(() => NotificationService().init());
    final repo = Get.put(BillRepository(
      local: SqliteBillSource(),
      remote: FirestoreBillSource(),
    ));
    final auth = Get.put(AuthService());

    notif.bind(repo, settings);

    // Saat status login berubah: mulai/berhenti sinkron data tagihan.
    Future<void> onUser(String? uid) async {
      if (uid == null) {
        await repo.stop();
        await notif.cancelAll();
      } else {
        await repo.start(uid);
        await notif.requestPermission();
      }
    }

    ever(auth.user, (u) => onUser(u?.uid));
    await onUser(auth.user.value?.uid);
  }
}
