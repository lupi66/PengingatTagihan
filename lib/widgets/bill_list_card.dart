import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../app/utils/bill_text.dart';
import '../models/bill.dart';
import 'bill_card.dart';
import 'bill_icon_tile.dart';

/// Kartu di Daftar Tagihan. [showFooter] true → ada baris pengingat + tombol
/// ("Tandai lunas" / "Batalkan"); false → kartu ringkas (sudah lunas).
class BillListCard extends StatelessWidget {
  const BillListCard({
    super.key,
    required this.bill,
    required this.showFooter,
    required this.onTap,
    required this.onToggle,
  });

  final Bill bill;
  final bool showFooter;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    if (!showFooter) {
      return BillCard(
        bill: bill,
        subtitle: BillText.listSubtitle(bill),
        statusLabel: 'Lunas',
        statusColor: AppColors.success,
        onTap: onTap,
      );
    }

    final paid = bill.isPaid;
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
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
                      Text(BillText.listSubtitle(bill),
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
                    Text(
                      paid ? 'Lunas' : 'Belum bayar',
                      style: AppText.labelMd(
                          paid ? AppColors.success : AppColors.warning),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Container(
            padding: const EdgeInsets.only(top: AppSpace.sm),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.outlineVariant)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: _reminderInfo()),
                const SizedBox(width: AppSpace.sm),
                GestureDetector(
                  onTap: onToggle,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.lg,
                      vertical: AppSpace.xs,
                    ),
                    decoration: BoxDecoration(
                      color: paid
                          ? AppColors.surfaceContainer
                          : AppColors.brandCharcoal,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      paid ? 'Batalkan' : 'Tandai lunas',
                      style: AppText.labelMd(
                          paid ? AppColors.onSurface : Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _reminderInfo() {
    final on = bill.reminderEnabled;
    final color = on ? AppColors.primary : AppColors.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(on ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
            size: 16, color: color),
        const SizedBox(width: AppSpace.xs),
        Flexible(
          child: Text(
            on ? 'Pengingat H-3 aktif' : 'Pengingat nonaktif',
            style: AppText.labelMd(color),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
