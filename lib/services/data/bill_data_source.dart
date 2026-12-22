import '../../models/bill.dart';

/// Hasil satu snapshot dari server.
class RemoteBills {
  const RemoteBills(this.bills, {required this.fromCache});

  final List<Bill> bills;

  /// true jika Firestore belum menghubungi server (data cache internalnya).
  final bool fromCache;
}

/// Penyimpanan jarak jauh (Firestore). Abstrak agar bisa diganti di tes.
abstract class RemoteBillSource {
  Stream<RemoteBills> watch(String userId);
  Future<void> upsert(Bill bill);
  Future<void> delete(String userId, String billId);
}

/// Isi penyimpanan di perangkat untuk satu pengguna.
class LocalBills {
  const LocalBills(
    this.bills, {
    this.unsent = const {},
    this.deleted = const {},
    this.syncedBefore = false,
  });

  final List<Bill> bills;

  /// Id tagihan yang ditambah/diubah tetapi belum diterima server.
  final Set<String> unsent;

  /// Id tagihan yang dihapus tetapi penghapusannya belum diterima server.
  final Set<String> deleted;

  /// true jika data server pernah diunduh di perangkat ini.
  final bool syncedBefore;
}

/// Penyimpanan di perangkat (SQLite), sumber data UTAMA aplikasi.
/// Abstrak agar bisa diganti di tes.
abstract class LocalBillSource {
  Future<LocalBills> load(String userId);

  /// Simpan data dari server. Perubahan lokal yang belum terkirim tidak
  /// boleh tertimpa.
  Future<void> saveFromServer(String userId, List<Bill> bills);

  /// Simpan perubahan lokal dan tandai "belum terkirim".
  Future<void> upsert(Bill bill);

  /// Hapus dari daftar; id-nya diingat sampai server ikut menghapus.
  Future<void> delete(String billId);

  /// Server sudah menerima perubahan untuk [billId].
  Future<void> markSynced(String billId);
}
