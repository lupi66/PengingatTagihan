import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../app/utils/formatters.dart';
import '../models/bill.dart';
import '../models/bill_summary.dart';
import '../models/load_status.dart';
import 'data/bill_data_source.dart';

/// Sumber data tagihan BERSAMA untuk semua halaman.
///
/// Alur data:
/// 1. Saat pengguna masuk, cache SQLite dimuat lebih dulu (bisa offline).
/// 2. Lalu berlangganan ke Firestore; setiap snapshot dari server menimpa
///    daftar di memori dan cache SQLite.
/// 3. Tambah/ubah/hapus langsung diterapkan ke memori + SQLite, lalu dikirim
///    ke Firestore (Firestore mengantre penulisan saat offline).
class BillRepository extends GetxService {
  BillRepository({required this.local, required this.remote});

  final LocalBillSource local;
  final RemoteBillSource remote;

  /// Daftar tagihan pengguna aktif. Controller mendengarkan perubahan ini.
  final RxList<Bill> bills = <Bill>[].obs;
  final Rx<LoadStatus> status = LoadStatus.idle.obs;

  /// Pesan galat terakhir (memuat atau menyimpan) untuk ditampilkan di UI.
  final RxnString errorMessage = RxnString();

  String? _userId;
  StreamSubscription<RemoteBills>? _sub;

  String? get userId => _userId;
  List<Bill> get unpaid => bills.where((b) => !b.isPaid).toList();
  List<Bill> get paid => bills.where((b) => b.isPaid).toList();

  Bill? byId(String id) => bills.firstWhereOrNull((b) => b.id == id);

  String nextId() => 'bill-${DateTime.now().microsecondsSinceEpoch}';

  /// Mulai memuat data untuk [userId]. Dipanggil saat login / sesi dipulihkan.
  Future<void> start(String userId) async {
    if (_userId == userId && _sub != null) return;
    await stop();
    _userId = userId;
    status.value = LoadStatus.loading;
    errorMessage.value = null;

    try {
      final cached = await local.load(userId);
      if (_userId != userId) return;
      if (cached.isNotEmpty) bills.assignAll(cached);
    } catch (e) {
      debugPrint('Gagal membaca cache SQLite: $e');
    }
    _listen(userId);
  }

  /// Coba sambungkan ulang ke server (tombol "Coba lagi").
  void retry() {
    final uid = _userId;
    if (uid == null) return;
    _sub?.cancel();
    status.value = LoadStatus.loading;
    errorMessage.value = null;
    _listen(uid);
  }

  void _listen(String userId) {
    _sub = remote.watch(userId).listen(
      (snap) {
        if (snap.fromCache) {
          // Belum tersambung ke server. Pakai data Firestore hanya jika
          // tidak kosong; kalau kosong, pertahankan cache SQLite.
          if (snap.bills.isNotEmpty) bills.assignAll(snap.bills);
          status.value = LoadStatus.offline;
          return;
        }
        bills.assignAll(snap.bills);
        status.value = LoadStatus.ready;
        errorMessage.value = null;
        local.replaceAll(userId, snap.bills).catchError(
            (Object e) => debugPrint('Gagal menyimpan cache: $e'));
      },
      onError: (Object e) {
        errorMessage.value = 'Tidak dapat terhubung ke server. '
            'Periksa koneksi internet lalu coba lagi.';
        status.value = bills.isEmpty ? LoadStatus.error : LoadStatus.offline;
      },
    );
  }

  /// Berhenti mendengarkan dan kosongkan data (logout).
  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
    _userId = null;
    bills.clear();
    status.value = LoadStatus.idle;
    errorMessage.value = null;
  }

  Future<void> add(Bill bill) => _save(bill);
  Future<void> update(Bill bill) => _save(bill);

  Future<void> delete(String id) async {
    final uid = _userId;
    if (uid == null) return;
    bills.removeWhere((b) => b.id == id);
    await local.delete(id);
    _sendRemote(() => remote.delete(uid, id));
  }

  /// Tandai lunas dan simpan tanggal pembayaran (PRD FR-21, FR-22).
  Future<void> markPaid(String id, {DateTime? at}) async {
    final b = byId(id);
    if (b == null || b.isPaid) return;
    await _save(b.copyWith(paidAt: at ?? AppClock.now()));
  }

  /// Batalkan status lunas jika salah catat (PRD FR-23).
  Future<void> markUnpaid(String id) async {
    final b = byId(id);
    if (b == null || !b.isPaid) return;
    await _save(b.copyWith(clearPaidAt: true));
  }

  Future<void> _save(Bill bill) async {
    final i = bills.indexWhere((b) => b.id == bill.id);
    if (i < 0) {
      bills.add(bill);
    } else {
      bills[i] = bill;
    }
    await local.upsert(bill);
    _sendRemote(() => remote.upsert(bill));
  }

  /// Penulisan ke Firestore tidak ditunggu: saat offline Future-nya baru
  /// selesai setelah tersambung lagi, padahal UI harus tetap responsif.
  void _sendRemote(Future<void> Function() op) {
    op().catchError((Object e) {
      errorMessage.value = 'Perubahan gagal disimpan ke server: $e';
    });
  }

  /// Ringkasan periode berjalan: tagihan yang jatuh tempo bulan ini, ditambah
  /// tagihan bulan lalu yang masih menunggak.
  BillSummary get summary => summarize(bills, AppClock.today);

  static BillSummary summarize(Iterable<Bill> all, DateTime today) {
    final scope = all.where((b) =>
        b.isDueIn(today.year, today.month) ||
        (!b.isPaid && b.dueDate.isBefore(DateTime(today.year, today.month))));
    var total = 0, unpaid = 0, paid = 0, unpaidCount = 0, paidCount = 0;
    for (final b in scope) {
      total += b.amount;
      if (b.isPaid) {
        paid += b.amount;
        paidCount++;
      } else {
        unpaid += b.amount;
        unpaidCount++;
      }
    }
    return BillSummary(
      total: total,
      activeCount: paidCount + unpaidCount,
      unpaidCount: unpaidCount,
      unpaid: unpaid,
      paidCount: paidCount,
      paid: paid,
    );
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
