import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../models/bill_summary.dart';

/// Kartu cobalt besar: total tagihan bulan ini.
class HeroTotalCard extends StatelessWidget {
  const HeroTotalCard({
    super.key,
    required this.summary,
    required this.onOpenReport,
  });

  final BillSummary summary;
  final VoidCallback onOpenReport;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: AppColors.brandCobalt,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total tagihan bulan ini',
                  style: AppText.labelMd(Colors.white)),
              Semantics(
                label: 'Buka laporan bulanan',
                button: true,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onOpenReport,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: AppColors.brandLime,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.north_east,
                        size: 16, color: AppColors.brandCharcoal),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Text(summary.totalAmount,
              style: AppText.displayLgMobile(Colors.white)),
          Text(
            '${summary.activeCount} tagihan aktif • '
            '${summary.paidPercent}% sudah lunas',
            style: AppText.bodySm(Colors.white),
          ),
        ],
      ),
    );
  }
}
