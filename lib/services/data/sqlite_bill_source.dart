import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../models/bill.dart';
import 'bill_data_source.dart';

/// Tagihan di SQLite, sumber data utama aplikasi. Semua halaman bisa dibuka
/// dan tagihan bisa diubah tanpa koneksi internet.
class SqliteBillSource implements LocalBillSource {
  // Nilai kolom `pending`.
  static const _synced = 0;
  static const _unsent = 1;
  static const _deleted = 2;

  SqliteBillSource({this.path});

  /// Lokasi file database. Hanya diisi di tes.
  final String? path;
  Future<Database>? _db;

  Future<Database> get _database => _db ??= _open();

  Future<Database> _open() async {
    return openDatabase(
      path ?? p.join(await getDatabasesPath(), 'moneymate.db'),
      version: 2,
      onCreate: (db, _) async {
        await db.execute('''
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
            note TEXT,
            pending INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await _createSyncTable(db);
      },
      // Versi 1 (aplikasi lama) belum punya penanda sinkronisasi.
      onUpgrade: (db, oldVersion, _) async {
        if (oldVersion < 2) {
          await db.execute(
              'ALTER TABLE bills ADD COLUMN pending INTEGER NOT NULL DEFAULT 0');
          await _createSyncTable(db);
        }
      },
    );
  }

  /// Mencatat pengguna yang datanya pernah diunduh dari server.
  static Future<void> _createSyncTable(Database db) =>
      db.execute('CREATE TABLE synced_users (user_id TEXT PRIMARY KEY)');

  @override
  Future<LocalBills> load(String userId) async {
    final db = await _database;
    final rows =
        await db.query('bills', where: 'user_id = ?', whereArgs: [userId]);
    final synced = await db
        .query('synced_users', where: 'user_id = ?', whereArgs: [userId]);
    Set<String> idsWith(int pending) => {
          for (final r in rows)
            if (r['pending'] == pending) r['id'] as String
        };
    return LocalBills(
      [
        for (final r in rows)
          if (r['pending'] != _deleted) _fromRow(r)
      ],
      unsent: idsWith(_unsent),
      deleted: idsWith(_deleted),
      syncedBefore: synced.isNotEmpty,
    );
  }

  @override
  Future<void> saveFromServer(String userId, List<Bill> bills) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete('bills',
          where: 'user_id = ? AND pending = ?', whereArgs: [userId, _synced]);
      final batch = txn.batch();
      for (final b in bills) {
        // Baris yang tersisa = perubahan belum terkirim → jangan ditimpa.
        batch.insert('bills', _toRow(b)..['pending'] = _synced,
            conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      batch.insert('synced_users', {'user_id': userId},
          conflictAlgorithm: ConflictAlgorithm.ignore);
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<void> upsert(Bill bill) async {
    await (await _database).insert('bills', _toRow(bill)..['pending'] = _unsent,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> delete(String billId) async {
    await (await _database).update('bills', {'pending': _deleted},
        where: 'id = ?', whereArgs: [billId]);
  }

  @override
  Future<void> markSynced(String billId) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete('bills',
          where: 'id = ? AND pending = ?', whereArgs: [billId, _deleted]);
      await txn.update('bills', {'pending': _synced},
          where: 'id = ?', whereArgs: [billId]);
    });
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
