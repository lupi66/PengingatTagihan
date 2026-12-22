import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../models/history_period.dart';

/// Kartu lavender: total terbayar pada periode.
class PaidSummaryCard extends StatelessWidget {
  const PaidSummaryCard({super.key, required this.period});

  final HistoryPeriod period;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: AppColors.brandLavender,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total terbayar ${period.shortLabel}',
                    style: AppText.labelMd(AppColors.brandCharcoal)),
                Text(period.totalPaid,
                    style: AppText.displayLgMobile(AppColors.brandCharcoal)),
                Text('${period.payments.length} transaksi utama tercatat lunas',
                    style: AppText.bodySm(AppColors.brandCharcoal)),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.brandLime,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.verified_outlined,
                size: 22, color: AppColors.brandCharcoal),
          ),
        ],
      ),
    );
  }
}
