import 'payment_history.dart';

/// Riwayat pembayaran untuk satu periode (bulan).
class HistoryPeriod {
  const HistoryPeriod({
    required this.shortLabel,
    required this.totalPaid,
    required this.payments,
  });

  /// Mis. "Des 2026" (dipakai di judul "Total terbayar Des 2026").
  final String shortLabel;

  /// Sudah diformat, mis. "Rp 1.620.000".
  final String totalPaid;
  final List<PaymentHistory> payments;
}
