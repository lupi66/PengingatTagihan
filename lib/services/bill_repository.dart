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
/// 1. SQLite adalah sumber utama: data dimuat dari sana dan langsung tampil,
///    tanpa menunggu internet.
/// 2. Tambah/ubah/hapus disimpan ke SQLite dengan tanda "belum terkirim",
///    lalu dikirim ke Firestore di latar belakang. Tanda dihapus setelah
///    server menerima; jika belum, dikirim ulang saat aplikasi dibuka lagi.
/// 3. Data dari server digabung ke SQLite. Perubahan lokal yang belum
///    terkirim selalu menang.
class BillRepository extends GetxService {
  BillRepository({
    required this.local,
    required this.remote,
    this.offlineDelay = const Duration(seconds: 4),
  });

  final LocalBillSource local;
  final RemoteBillSource remote;

  /// Jeda sebelum pita "Offline" tampil, supaya tidak berkedip setiap kali
  /// aplikasi dibuka dan koneksi masih disambungkan.
  final Duration offlineDelay;

  /// Daftar tagihan pengguna aktif. Controller mendengarkan perubahan ini.
  final RxList<Bill> bills = <Bill>[].obs;
  final Rx<LoadStatus> status = LoadStatus.idle.obs;

  /// Pesan galat terakhir (memuat atau menyimpan) untuk ditampilkan di UI.
  final RxnString errorMessage = RxnString();

  /// true selama server terjangkau.
  final RxBool connected = false.obs;

  String? _userId;
  StreamSubscription<RemoteBills>? _sub;
  Timer? _offlineTimer;
  bool _localReady = false;

  /// Perubahan yang belum diterima server: id → tagihan (null = dihapus).
  final Map<String, Bill?> _unsent = {};

  /// Bagian dari [_unsent] yang sedang dikirim.
  final Map<String, Bill?> _sending = {};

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
      final saved = await local.load(userId);
      if (_userId != userId) return;
      _localReady = true;
      // Tagihan yang sempat ditambah selama pemuatan jangan sampai hilang.
      final added = bills.where((b) => _unsent.containsKey(b.id)).toList();
      bills.assignAll([
        ...saved.bills.where((b) => !_unsent.containsKey(b.id)),
        ...added,
      ]);
      for (final b in saved.bills) {
        if (saved.unsent.contains(b.id)) _unsent.putIfAbsent(b.id, () => b);
      }
      for (final id in saved.deleted) {
        _unsent.putIfAbsent(id, () => null);
      }
      // Langsung siap dipakai. Hanya login pertama di HP ini yang perlu
      // menunggu data dari server.
      if (saved.syncedBefore || bills.isNotEmpty) {
        status.value = LoadStatus.ready;
      }
    } catch (e) {
      debugPrint('Gagal membaca SQLite: $e');
      if (_userId != userId) return;
    }
    _listen(userId);
    _sendAll();
  }

  /// Coba sambungkan ulang ke server (tombol "Coba lagi" / "Sinkronkan").
  void retry() {
    final uid = _userId;
    if (uid == null) return;
    _sub?.cancel();
    _offlineTimer?.cancel();
    _offlineTimer = null;
    status.value = _localReady ? LoadStatus.ready : LoadStatus.loading;
    errorMessage.value = null;
    _listen(uid);
    _sendAll();
  }

  void _listen(String userId) {
    _sub = remote.watch(userId).listen(
      (snap) {
        if (snap.fromCache) {
          // Belum tersambung ke server: tetap memakai data SQLite.
          connected.value = false;
          _offlineTimer ??= Timer(
              offlineDelay, () => status.value = LoadStatus.offline);
          return;
        }
        _offlineTimer?.cancel();
        _offlineTimer = null;
        _mergeFromServer(userId, snap.bills);
        status.value = LoadStatus.ready;
        errorMessage.value = null;
        connected.value = true;
      },
      onError: (Object e) {
        errorMessage.value = 'Tidak dapat terhubung ke server. '
            'Periksa koneksi internet lalu coba lagi.';
        connected.value = false;
        _offlineTimer?.cancel();
        _offlineTimer = null;
        status.value = _localReady ? LoadStatus.offline : LoadStatus.error;
      },
    );
  }

  void _mergeFromServer(String userId, List<Bill> server) {
    final fromServer =
        server.where((b) => !_unsent.containsKey(b.id)).toList();
    bills.assignAll([
      ...fromServer,
      ...bills.where((b) => _unsent.containsKey(b.id)),
    ]);
    local.saveFromServer(userId, fromServer).catchError(
        (Object e) => debugPrint('Gagal menyimpan ke SQLite: $e'));
  }

  /// Berhenti mendengarkan dan kosongkan data (logout).
  Future<void> stop() async {
    final sub = _sub;
    _sub = null;
    _userId = null;
    _offlineTimer?.cancel();
    _offlineTimer = null;
    _localReady = false;
    _unsent.clear();
    _sending.clear();
    connected.value = false;
    bills.clear();
    status.value = LoadStatus.idle;
    errorMessage.value = null;
    await sub?.cancel();
  }

  Future<void> add(Bill bill) => _save(bill);
  Future<void> update(Bill bill) => _save(bill);

  Future<void> delete(String id) async {
    if (_userId == null) return;
    _unsent[id] = null;
    bills.removeWhere((b) => b.id == id);
    await local.delete(id);
    _send(id);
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
    _unsent[bill.id] = bill;
    final i = bills.indexWhere((b) => b.id == bill.id);
    if (i < 0) {
      bills.add(bill);
    } else {
      bills[i] = bill;
    }
    await local.upsert(bill);
    _send(bill.id);
  }

  void _sendAll() => _unsent.keys.toList().forEach(_send);

  /// Kirim satu perubahan ke Firestore. Tidak ditunggu oleh UI: saat offline
  /// Future-nya baru selesai setelah tersambung lagi.
  Future<void> _send(String id) async {
    final uid = _userId;
    if (uid == null || !_unsent.containsKey(id)) return;
    final change = _unsent[id];
    if (_sending.containsKey(id) && identical(_sending[id], change)) return;
    _sending[id] = change;
    try {
      await (change == null ? remote.delete(uid, id) : remote.upsert(change));
      // Sudah logout atau diubah lagi selama pengiriman → jangan ditandai.
      if (_userId != uid ||
          !_unsent.containsKey(id) ||
          !identical(_unsent[id], change)) {
        return;
      }
      _unsent.remove(id);
      await local.markSynced(id);
    } catch (e) {
      // Tetap bertanda "belum terkirim" dan dikirim ulang nanti.
      debugPrint('Perubahan $id belum terkirim: $e');
    } finally {
      if (identical(_sending[id], change)) _sending.remove(id);
    }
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
    _offlineTimer?.cancel();
    super.onClose();
  }
}
