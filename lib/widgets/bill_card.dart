import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../models/bill.dart';
import 'bill_icon_tile.dart';

/// Kartu tagihan satu baris: ikon, judul + [subtitle], nominal + [statusLabel].
class BillCard extends StatelessWidget {
  const BillCard({
    super.key,
    required this.bill,
    required this.subtitle,
    required this.statusLabel,
    required this.statusColor,
    required this.onTap,
  });

  final Bill bill;
  final String subtitle;
  final String statusLabel;
  final Color statusColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpace.lg),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Row(
            children: [
              BillIconTile(bill: bill),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bill.title,
                        style: AppText.titleMd(AppColors.onSurface),
                        overflow: TextOverflow.ellipsis),
                    Text(subtitle,
                        style: AppText.bodySm(AppColors.onSurfaceVariant),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(bill.amountLabel,
                      style: AppText.titleMdNumber(AppColors.onSurface)),
                  Text(statusLabel, style: AppText.labelMd(statusColor)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
