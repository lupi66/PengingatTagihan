import '../app/utils/formatters.dart';

/// Ringkasan dashboard untuk periode berjalan (PRD FR-06 s.d. FR-08).
class BillSummary {
  const BillSummary({
    required this.total,
    required this.activeCount,
    required this.unpaidCount,
    required this.unpaid,
    required this.paidCount,
    required this.paid,
  });

  static const empty = BillSummary(
      total: 0, activeCount: 0, unpaidCount: 0, unpaid: 0, paidCount: 0, paid: 0);

  final int total;
  final int activeCount;
  final int unpaidCount;
  final int unpaid;
  final int paidCount;
  final int paid;

  String get totalAmount => Fmt.rupiah(total);
  String get unpaidAmount => Fmt.rupiah(unpaid);
  String get paidAmount => Fmt.rupiah(paid);
  int get paidPercent =>
      activeCount == 0 ? 0 : (paidCount * 100 / activeCount).round();
}
