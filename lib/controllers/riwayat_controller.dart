import 'package:get/get.dart';

import '../app/utils/formatters.dart';
import '../models/history_period.dart';
import '../services/bill_repository.dart';
import '../services/riwayat_service.dart';
import 'bill_repo_listener.dart';

/// State halaman Riwayat Pembayaran: periode (chip) yang dipilih.
class RiwayatController extends GetxController with BillRepoListener {
  RiwayatController({BillRepository? repository})
      : repo = repository ?? Get.find<BillRepository>(),
        _periods = RiwayatService.recentPeriods(AppClock.today);

  @override
  final BillRepository repo;
  final RiwayatService _service = const RiwayatService();
  final List<RiwayatPeriod> _periods;
  int _selectedIndex = 0;

  List<String> get periods => _periods.map((p) => p.label).toList();
  int get selectedIndex => _selectedIndex;

  /// null = tidak ada pembayaran pada periode ini.
  HistoryPeriod? get data => _service.forPeriod(repo.bills, _periods[_selectedIndex]);

  void selectPeriod(int index) {
    if (index == _selectedIndex || index < 0 || index >= _periods.length) {
      return;
    }
    _selectedIndex = index;
    update();
  }
}
