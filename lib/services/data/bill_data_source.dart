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

/// Penyimpanan di perangkat (SQLite). Abstrak agar bisa diganti di tes.
abstract class LocalBillSource {
  Future<List<Bill>> load(String userId);
  Future<void> replaceAll(String userId, List<Bill> bills);
  Future<void> upsert(Bill bill);
  Future<void> delete(String billId);
}
