/// Statistik satu bulan untuk halaman Laporan Bulanan.
class MonthStats {
  const MonthStats({
    required this.year,
    required this.month,
    required this.paidAmount,
    required this.unpaidAmount,
    required this.paidCount,
    required this.unpaidCount,
  });

  final int year;
  final int month;
  final int paidAmount;
  final int unpaidAmount;
  final int paidCount;
  final int unpaidCount;

  int get totalAmount => paidAmount + unpaidAmount;
  int get billCount => paidCount + unpaidCount;
  bool get isEmpty => billCount == 0;

  /// Persentase nominal yang sudah dibayar (0–100).
  int get progressPercent =>
      totalAmount == 0 ? 0 : (paidAmount * 100 / totalAmount).round();
}
