import 'package:get/get.dart';

import '../app/utils/formatters.dart';
import '../models/category_spend.dart';
import '../models/month_stats.dart';
import '../models/payment_history.dart';
import '../services/bill_repository.dart';
import '../services/report_service.dart';
import '../services/riwayat_service.dart';
import 'bill_repo_listener.dart';

/// State halaman Laporan Bulanan: bulan & tahun yang dipilih.
class LaporanController extends GetxController with BillRepoListener {
  LaporanController({BillRepository? repository})
      : repo = repository ?? Get.find<BillRepository>() {
    final t = AppClock.today;
    _year = t.year;
    _month = t.month;
  }

  final ReportService _service = const ReportService();
  @override
  final BillRepository repo;

  late int _year;
  late int _month; // 1–12

  int get year => _year;
  int get month => _month;

  /// Batas pilihan: 5 tahun ke belakang s.d. 1 tahun ke depan.
  bool get canGoPrevious => _year * 12 + _month > (AppClock.today.year - 5) * 12 + 1;
  bool get canGoNext => _year * 12 + _month < (AppClock.today.year + 1) * 12 + 12;

  String get monthLabel => Fmt.monthYear(_year, _month);

  MonthStats get stats => _service.statsFor(repo.bills, _year, _month);
  List<CategorySpend> get categories =>
      _service.categoriesFor(repo.bills, _year, _month);

  String get categorySubtitle => stats.isEmpty
      ? 'Belum ada tagihan pada ${Fmt.monthYearShort(_year, _month)}'
      : 'Total ${Fmt.rupiah(stats.totalAmount)} pada '
          '${Fmt.monthYearShort(_year, _month)}';

  int get paidCount => repo.paid.length;

  /// 3 pembayaran terbaru.
  List<PaymentHistory> get history => RiwayatService.paidNewestFirst(repo.bills)
      .take(3)
      .map((b) => RiwayatService.toPayment(b, withIcon: false))
      .toList();

  void step(int delta) {
    final d = DateTime(_year, _month + delta);
    select(d.year, d.month);
  }

  void select(int year, int month) {
    if (year == _year && month == _month) return;
    _year = year;
    _month = month;
    update();
  }
}
