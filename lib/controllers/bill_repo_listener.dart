import 'package:get/get.dart';

import '../models/load_status.dart';
import '../services/bill_repository.dart';

/// Mixin untuk controller yang menampilkan data tagihan: memanggil
/// `update()` setiap kali data atau status muat berubah, sehingga semua
/// halaman selalu konsisten (PRD NFR-07).
mixin BillRepoListener on GetxController {
  BillRepository get repo;

  final List<Worker> _repoWorkers = [];

  LoadStatus get loadStatus => repo.status.value;

  /// Pemuatan pertama dan belum ada data cache → tampilkan indikator loading.
  bool get isLoading =>
      repo.bills.isEmpty &&
      (loadStatus == LoadStatus.loading || loadStatus == LoadStatus.idle);

  /// Gagal memuat dan tidak ada cache → tampilkan pesan galat + coba lagi.
  bool get hasError => loadStatus == LoadStatus.error;

  /// Menampilkan data dari cache karena server tidak terjangkau.
  bool get isOffline => loadStatus == LoadStatus.offline;

  String get errorMessage =>
      repo.errorMessage.value ?? 'Gagal memuat data tagihan.';

  void retry() => repo.retry();

  @override
  void onInit() {
    super.onInit();
    _repoWorkers
      ..add(ever(repo.bills, (_) => update()))
      ..add(ever(repo.status, (_) => update()))
      ..add(ever(repo.errorMessage, (_) => update()));
  }

  @override
  void onClose() {
    for (final w in _repoWorkers) {
      w.dispose();
    }
    super.onClose();
  }
}
