import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../models/bill.dart';
import 'bill_data_source.dart';

/// Cache tagihan di SQLite agar daftar, detail, riwayat, dan laporan tetap
/// bisa dibuka tanpa koneksi internet.
class SqliteBillSource implements LocalBillSource {
  Database? _db;

  Future<Database> get _database async {
    return _db ??= await openDatabase(
      p.join(await getDatabasesPath(), 'moneymate.db'),
      version: 1,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE bills (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          name TEXT NOT NULL,
          category TEXT NOT NULL,
          amount INTEGER NOT NULL,
          due_date INTEGER NOT NULL,
          status INTEGER NOT NULL,
          paid_at INTEGER,
          reminder_enabled INTEGER NOT NULL,
          note TEXT
        )
      '''),
    );
  }

  @override
  Future<List<Bill>> load(String userId) async {
    final rows = await (await _database)
        .query('bills', where: 'user_id = ?', whereArgs: [userId]);
    return rows.map(_fromRow).toList();
  }

  @override
  Future<void> replaceAll(String userId, List<Bill> bills) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete('bills', where: 'user_id = ?', whereArgs: [userId]);
      final batch = txn.batch();
      for (final b in bills) {
        batch.insert('bills', _toRow(b));
      }
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<void> upsert(Bill bill) async {
    await (await _database).insert('bills', _toRow(bill),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> delete(String billId) async {
    await (await _database)
        .delete('bills', where: 'id = ?', whereArgs: [billId]);
  }

  static Map<String, Object?> _toRow(Bill b) => {
        'id': b.id,
        'user_id': b.userId,
        'name': b.title,
        'category': b.category.name,
        'amount': b.amount,
        'due_date': b.dueDate.millisecondsSinceEpoch,
        'status': b.isPaid ? 1 : 0,
        'paid_at': b.paidAt?.millisecondsSinceEpoch,
        'reminder_enabled': b.reminderEnabled ? 1 : 0,
        'note': b.notes,
      };

  static Bill _fromRow(Map<String, Object?> r) {
    DateTime? date(Object? v) =>
        v is int ? DateTime.fromMillisecondsSinceEpoch(v) : null;
    return Bill.fromMap({
      'id': r['id'],
      'userId': r['user_id'],
      'name': r['name'],
      'category': r['category'],
      'amount': r['amount'],
      'dueDate': date(r['due_date']),
      'status': r['status'] == 1,
      'paidAt': date(r['paid_at']),
      'reminderEnabled': r['reminder_enabled'] == 1,
      'note': r['note'],
    });
  }
}
