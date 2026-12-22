import 'package:flutter/material.dart';

import '../../models/bill.dart';
import '../theme/app_colors.dart';
import 'formatters.dart';

/// Teks & warna turunan dari sebuah [Bill], dipakai lintas halaman.
class BillText {
  BillText._();

  static String paidSubtitle(Bill b) =>
      '${b.category.label} • Dibayar ${Fmt.dayMonth(b.paidAt!)}';

  /// Subjudul di Home: "Internet • 18 Des 2026".
  static String homeSubtitle(Bill b) => b.isPaid
      ? paidSubtitle(b)
      : '${b.category.label} • ${Fmt.dateShort(b.dueDate)}';

  /// Subjudul di Daftar Tagihan: "Internet • Jatuh tempo 18 Des".
  static String listSubtitle(Bill b) => b.isPaid
      ? paidSubtitle(b)
      : '${b.category.label} • Jatuh tempo ${Fmt.dayMonth(b.dueDate)}';

  static String countdown(int days) {
    if (days < 0) return 'Terlambat ${-days} hari';
    if (days == 0) return 'Hari ini';
    if (days == 1) return 'Besok';
    return '$days hari lagi';
  }

  static Color countdownColor(int days) =>
      days <= 3 ? AppColors.warning : AppColors.onSurfaceVariant;

  /// Teks badge di kartu pengingat Home.
  static String reminderBadge(int days) {
    if (days < 0) return 'Terlambat';
    if (days == 0) return 'Jatuh tempo hari ini';
    return 'Besok jatuh tempo';
  }
}
