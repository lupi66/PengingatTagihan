import '../app/utils/formatters.dart';
import '../models/bill.dart';
import '../models/history_period.dart';
import '../models/payment_history.dart';

/// Satu periode (bulan) pilihan di halaman Riwayat.
class RiwayatPeriod {
  const RiwayatPeriod(this.year, this.month);

  final int year;
  final int month;

  String get label => Fmt.monthYear(year, month);
  String get shortLabel => Fmt.monthYearShort(year, month);
}

/// Riwayat pembayaran dihitung dari tagihan yang sudah lunas, dikelompokkan
/// berdasarkan bulan tanggal pembayaran (PRD FR-27 s.d. FR-29).
class RiwayatService {
  const RiwayatService();

  /// [count] bulan terakhir, mulai dari bulan [today].
  static List<RiwayatPeriod> recentPeriods(DateTime today, {int count = 6}) => [
        for (var i = 0; i < count; i++)
          RiwayatPeriod(
            DateTime(today.year, today.month - i).year,
            DateTime(today.year, today.month - i).month,
          ),
      ];

  static PaymentHistory toPayment(Bill b, {bool withIcon = true}) {
    final date = 'Dibayar ${Fmt.dateShort(b.paidAt!)}';
    return withIcon
        ? PaymentHistory(
            title: b.title, date: date, amount: b.amountLabel, icon: b.icon)
        : PaymentHistory(title: b.title, date: date, amount: b.amountLabel);
  }

  /// Tagihan lunas, terbaru dulu.
  static List<Bill> paidNewestFirst(Iterable<Bill> bills) =>
      bills.where((b) => b.isPaid).toList()
        ..sort((a, b) => b.paidAt!.compareTo(a.paidAt!));

  /// null = tidak ada pembayaran pada periode ini.
  HistoryPeriod? forPeriod(Iterable<Bill> bills, RiwayatPeriod p) {
    final inMonth = paidNewestFirst(bills)
        .where((b) => b.isPaidIn(p.year, p.month))
        .toList();
    if (inMonth.isEmpty) return null;
    final total = inMonth.fold<int>(0, (a, b) => a + b.amount);
    return HistoryPeriod(
      shortLabel: p.shortLabel,
      totalPaid: Fmt.rupiah(total),
      payments: inMonth.map(toPayment).toList(),
    );
  }
}
