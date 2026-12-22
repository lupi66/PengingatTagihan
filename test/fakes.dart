import 'dart:async';

import 'package:uasmobile/models/bill.dart';
import 'package:uasmobile/models/bill_category.dart';
import 'package:uasmobile/services/data/bill_data_source.dart';

/// Pengganti SQLite di memori, dengan aturan yang sama.
class FakeLocal implements LocalBillSource {
  final Map<String, Bill> rows = {};
  final Set<String> unsent = {};
  final Set<String> deleted = {};
  final Set<String> syncedUsers = {};
  bool broken = false;

  @override
  Future<LocalBills> load(String userId) async {
    if (broken) throw Exception('SQLite rusak');
    return LocalBills(
      rows.values.where((b) => b.userId == userId).toList(),
      unsent: {...unsent},
      deleted: {...deleted},
      syncedBefore: syncedUsers.contains(userId),
    );
  }

  @override
  Future<void> saveFromServer(String userId, List<Bill> bills) async {
    rows.removeWhere((id, b) => b.userId == userId && !unsent.contains(id));
    for (final b in bills) {
      if (!deleted.contains(b.id)) rows.putIfAbsent(b.id, () => b);
    }
    syncedUsers.add(userId);
  }

  @override
  Future<void> upsert(Bill bill) async {
    rows[bill.id] = bill;
    unsent.add(bill.id);
  }

  @override
  Future<void> delete(String billId) async {
    rows.remove(billId);
    unsent.remove(billId);
    deleted.add(billId);
  }

  @override
  Future<void> markSynced(String billId) async {
    unsent.remove(billId);
    deleted.remove(billId);
  }
}

class FakeRemote implements RemoteBillSource {
  final StreamController<RemoteBills> controller =
      StreamController<RemoteBills>.broadcast();
  final List<Bill> upserts = [];
  final List<String> deletes = [];

  /// Selama offline, pengiriman tidak pernah selesai (seperti Firestore).
  bool offline = false;
  Future<void> _reply() =>
      offline ? Completer<void>().future : Future<void>.value();

  void emit(List<Bill> bills, {bool fromCache = false}) =>
      controller.add(RemoteBills(bills, fromCache: fromCache));

  @override
  Stream<RemoteBills> watch(String userId) => controller.stream;

  @override
  Future<void> upsert(Bill bill) {
    upserts.add(bill);
    return _reply();
  }

  @override
  Future<void> delete(String userId, String billId) {
    deletes.add(billId);
    return _reply();
  }
}

/// Pembuat tagihan contoh untuk tes.
Bill bill(String id,
        {int amount = 100000,
        DateTime? due,
        DateTime? paidAt,
        String user = 'u1',
        BillCategory cat = BillCategory.internet,
        bool reminder = true}) =>
    Bill(
      id: id,
      userId: user,
      title: 'Tagihan $id',
      category: cat,
      amount: amount,
      dueDate: due ?? DateTime(2026, 12, 20),
      paidAt: paidAt,
      reminderEnabled: reminder,
    );
