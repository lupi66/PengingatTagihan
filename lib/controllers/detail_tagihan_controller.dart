import 'package:get/get.dart';

import '../models/bill.dart';
import '../services/bill_repository.dart';
import 'bill_repo_listener.dart';

/// State Detail Tagihan untuk satu [billId].
class DetailTagihanController extends GetxController with BillRepoListener {
  DetailTagihanController({required this.billId, BillRepository? repository})
      : repo = repository ?? Get.find<BillRepository>();

  final String billId;
  @override
  final BillRepository repo;
  Bill? _lastKnown;

  /// null = tidak pernah ditemukan. Setelah dihapus tetap mengembalikan data
  /// terakhir supaya halaman tidak berubah mendadak selama animasi keluar.
  Bill? get bill {
    final b = repo.byId(billId);
    if (b != null) _lastKnown = b;
    return b ?? _lastKnown;
  }

  Future<void> markPaid() => repo.markPaid(billId);
  Future<void> markUnpaid() => repo.markUnpaid(billId);
  Future<void> delete() => repo.delete(billId);
}
