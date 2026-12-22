import 'package:flutter/painting.dart';

import '../models/bill.dart';
import '../models/bill_category.dart';
import '../models/category_spend.dart';
import '../models/month_stats.dart';

/// Perhitungan laporan bulanan dari data tagihan (PRD FR-30 s.d. FR-34).
/// Tagihan masuk ke bulan sesuai tanggal jatuh temponya.
class ReportService {
  const ReportService();

  static const List<int> _palette = [
    0xFF3760F9, // brandCobalt
    0xFF17161B, // brandCharcoal
    0xFFB7E33A, // lime lebih gelap agar terlihat di latar putih
    0xFF9C9AF0, // lavender lebih gelap
    0xFF006E2D, // success
    0xFF904D00, // warning
  ];

  MonthStats statsFor(Iterable<Bill> bills, int year, int month) {
    var paid = 0, unpaid = 0, paidCount = 0, unpaidCount = 0;
    for (final b in bills.where((b) => b.isDueIn(year, month))) {
      if (b.isPaid) {
        paid += b.amount;
        paidCount++;
      } else {
        unpaid += b.amount;
        unpaidCount++;
      }
    }
    return MonthStats(
      year: year,
      month: month,
      paidAmount: paid,
      unpaidAmount: unpaid,
      paidCount: paidCount,
      unpaidCount: unpaidCount,
    );
  }

  /// Pengeluaran per kategori pada bulan tersebut, terbesar dulu.
  List<CategorySpend> categoriesFor(Iterable<Bill> bills, int year, int month) {
    final sums = <BillCategory, int>{};
    for (final b in bills.where((b) => b.isDueIn(year, month))) {
      sums[b.category] = (sums[b.category] ?? 0) + b.amount;
    }
    final total = sums.values.fold<int>(0, (a, b) => a + b);
    if (total == 0) return const [];
    final entries = sums.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return [
      for (final e in entries)
        CategorySpend(
          category: e.key,
          amount: e.value,
          percent: (e.value * 100 / total).round(),
          color: Color(
              _palette[BillCategory.values.indexOf(e.key) % _palette.length]),
        ),
    ];
  }
}
