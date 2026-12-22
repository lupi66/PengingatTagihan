import 'package:get/get.dart';

import '../app/utils/formatters.dart';
import '../models/bill.dart';
import '../models/bill_summary.dart';
import '../services/auth_service.dart';
import '../services/bill_repository.dart';
import 'bill_repo_listener.dart';

enum DashFilter { all, unpaid, paid }

/// State halaman Home (dashboard).
class HomeController extends GetxController with BillRepoListener {
  HomeController({BillRepository? repository, AuthService? auth})
      : repo = repository ?? Get.find<BillRepository>(),
        _auth = auth ?? Get.find<AuthService>();

  @override
  final BillRepository repo;
  final AuthService _auth;

  DashFilter _filter = DashFilter.all;
  Worker? _userWorker;

  /// Tagihan yang ditandai lunas SELAMA halaman ini terbuka. Tetap tampil di
  /// daftar "belum dibayar" agar kartunya menampilkan konfirmasi "Lunas".
  final Set<String> _sessionPaid = <String>{};

  String get todayLabel => Fmt.dateWithDay(AppClock.now());
  String get greeting =>
      '${Fmt.greeting(AppClock.now())}, ${_auth.user.value?.firstName ?? ''}!';
  String get periodLabel {
    final t = AppClock.today;
    return Fmt.monthYear(t.year, t.month);
  }

  DashFilter get filter => _filter;
  BillSummary get summary => repo.summary;

  String get listHeading => switch (_filter) {
        DashFilter.paid => 'Tagihan sudah lunas',
        DashFilter.unpaid => 'Tagihan belum dibayar',
        DashFilter.all => 'Jatuh tempo terdekat',
      };

  List<Bill> get visibleBills {
    final all = repo.bills;
    if (_filter == DashFilter.paid) {
      final t = AppClock.today;
      return all.where((b) => b.isPaid && b.isDueIn(t.year, t.month)).toList()
        ..sort((a, b) => b.paidAt!.compareTo(a.paidAt!));
    }
    final list = all
        .where((b) => !b.isPaid || _sessionPaid.contains(b.id))
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    // "Jatuh tempo terdekat" hanya 3 teratas; filter "belum bayar" semuanya.
    return _filter == DashFilter.all ? list.take(3).toList() : list;
  }

  /// Kartu dengan badge pengingat + tombol "Tandai lunas":
  /// jatuh tempo ≤ besok (termasuk terlambat), bukan di tab "Lunas".
  bool showsReminderCard(Bill b) =>
      _filter != DashFilter.paid && b.daysUntilDue <= 1;

  @override
  void onInit() {
    super.onInit();
    // Sapaan memakai nama akun, jadi ikut berubah setelah akun diedit.
    _userWorker = ever(_auth.user, (_) => update());
  }

  @override
  void onClose() {
    _userWorker?.dispose();
    super.onClose();
  }

  void setFilter(DashFilter value) {
    if (_filter == value) return;
    _filter = value;
    update();
  }

  Future<void> markPaid(String billId) async {
    _sessionPaid.add(billId);
    await repo.markPaid(billId);
  }
}
