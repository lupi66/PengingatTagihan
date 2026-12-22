import 'dart:async';

import 'package:uasmobile/models/bill.dart';
import 'package:uasmobile/models/bill_category.dart';
import 'package:uasmobile/services/data/bill_data_source.dart';

class FakeLocal implements LocalBillSource {
  final Map<String, Bill> rows = {};

  @override
  Future<List<Bill>> load(String userId) async =>
      rows.values.where((b) => b.userId == userId).toList();

  @override
  Future<void> replaceAll(String userId, List<Bill> bills) async {
    rows.removeWhere((_, b) => b.userId == userId);
    for (final b in bills) {
      rows[b.id] = b;
    }
  }

  @override
  Future<void> upsert(Bill bill) async => rows[bill.id] = bill;

  @override
  Future<void> delete(String billId) async => rows.remove(billId);
}

class FakeRemote implements RemoteBillSource {
  final StreamController<RemoteBills> controller =
      StreamController<RemoteBills>.broadcast();
  final List<Bill> upserts = [];
  final List<String> deletes = [];

  void emit(List<Bill> bills, {bool fromCache = false}) =>
      controller.add(RemoteBills(bills, fromCache: fromCache));

  @override
  Stream<RemoteBills> watch(String userId) => controller.stream;

  @override
  Future<void> upsert(Bill bill) async => upserts.add(bill);

  @override
  Future<void> delete(String userId, String billId) async =>
      deletes.add(billId);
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
