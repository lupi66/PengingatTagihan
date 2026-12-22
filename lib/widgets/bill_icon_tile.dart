import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../models/bill.dart';

/// Kotak ikon 44×44. Lunas = hijau; belum lunas & jatuh tempo ≤ 3 hari =
/// lavender; lainnya = abu.
class BillIconTile extends StatelessWidget {
  const BillIconTile({super.key, required this.bill});

  final Bill bill;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    if (bill.isPaid) {
      bg = AppColors.successContainer;
      fg = AppColors.onSuccessContainer;
    } else if (bill.daysUntilDue <= 3) {
      bg = AppColors.brandLavender;
      fg = AppColors.brandCharcoal;
    } else {
      bg = AppColors.surfaceContainer;
      fg = AppColors.onSurface;
    }

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Icon(bill.icon, size: 22, color: fg),
    );
  }
}
