import 'package:flutter/material.dart';

import '../app/utils/formatters.dart';
import 'bill_category.dart';

/// Satu tagihan milik seorang pengguna (lihat PRD bagian 8.2).
class Bill {
  const Bill({
    required this.id,
    required this.userId,
    required this.title,
    required this.category,
    required this.amount,
    required this.dueDate,
    this.reminderEnabled = true,
    this.notes = '',
    this.paidAt,
  });

  final String id;

  /// uid Firebase pemilik tagihan.
  final String userId;
  final String title;
  final BillCategory category;

  /// Rupiah utuh, mis. 385000.
  final int amount;
  final DateTime dueDate;
  final bool reminderEnabled;
  final String notes;

  /// null = belum dibayar. Diisi saat status diubah menjadi lunas.
  final DateTime? paidAt;

  /// Status pembayaran (PRD: `status` Boolean).
  bool get isPaid => paidAt != null;
  IconData get icon => category.icon;
  String get amountLabel => Fmt.rupiah(amount);
  int get daysUntilDue => Fmt.daysUntil(dueDate);

  /// Teks untuk pencarian (judul + kategori, huruf kecil).
  String get searchKey => '$title ${category.label}'.toLowerCase();

  bool isDueIn(int year, int month) =>
      dueDate.year == year && dueDate.month == month;

  bool isPaidIn(int year, int month) =>
      paidAt != null && paidAt!.year == year && paidAt!.month == month;

  Bill copyWith({
    String? title,
    BillCategory? category,
    int? amount,
    DateTime? dueDate,
    bool? reminderEnabled,
    String? notes,
    DateTime? paidAt,
    bool clearPaidAt = false,
  }) {
    return Bill(
      id: id,
      userId: userId,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      notes: notes ?? this.notes,
      paidAt: clearPaidAt ? null : (paidAt ?? this.paidAt),
    );
  }

  /// Bentuk netral (tanggal tetap DateTime). Konversi ke tipe Firestore /
  /// SQLite dilakukan di masing-masing data source.
  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'name': title,
        'category': category.name,
        'amount': amount,
        'dueDate': dueDate,
        'status': isPaid,
        'paidAt': paidAt,
        'reminderEnabled': reminderEnabled,
        'note': notes,
      };

  factory Bill.fromMap(Map<String, dynamic> m) {
    final paid = m['status'] == true;
    return Bill(
      id: m['id'] as String,
      userId: m['userId'] as String? ?? '',
      title: m['name'] as String? ?? '',
      category: BillCategory.fromName(m['category'] as String?),
      amount: (m['amount'] as num?)?.toInt() ?? 0,
      dueDate: m['dueDate'] as DateTime,
      reminderEnabled: m['reminderEnabled'] != false,
      notes: m['note'] as String? ?? '',
      paidAt: paid ? (m['paidAt'] as DateTime? ?? m['dueDate'] as DateTime) : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Bill &&
      other.id == id &&
      other.userId == userId &&
      other.title == title &&
      other.category == category &&
      other.amount == amount &&
      other.dueDate == dueDate &&
      other.reminderEnabled == reminderEnabled &&
      other.notes == notes &&
      other.paidAt == paidAt;

  @override
  int get hashCode => Object.hash(id, userId, title, category, amount, dueDate,
      reminderEnabled, notes, paidAt);
}
