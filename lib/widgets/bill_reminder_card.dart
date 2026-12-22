import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../app/utils/bill_text.dart';
import '../app/utils/formatters.dart';
import '../models/bill.dart';
import 'bill_icon_tile.dart';

/// Kartu tagihan Home dengan footer: badge pengingat + tombol "Tandai lunas".
/// Setelah lunas (bill.isPaid) badge & tombol berubah jadi konfirmasi.
class BillReminderCard extends StatelessWidget {
  const BillReminderCard({
    super.key,
    required this.bill,
    required this.subtitle,
    required this.onMarkPaid,
    required this.onTap,
  });

  final Bill bill;
  final String subtitle;
  final VoidCallback onMarkPaid;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
                      Text(subtitle,
                          style: AppText.bodySm(AppColors.onSurfaceVariant),
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Text(bill.amountLabel,
                    style: AppText.titleMdNumber(AppColors.onSurface)),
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
                Flexible(child: _badge()),
                const SizedBox(width: AppSpace.sm),
                _button(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge() {
    final paid = bill.isPaid;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.xs,
      ),
      decoration: BoxDecoration(
        color: paid ? AppColors.successContainer : AppColors.warningContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!paid) ...[
            const Icon(Icons.notifications_active_outlined,
                size: 14, color: AppColors.onWarningContainer),
            const SizedBox(width: AppSpace.xs),
          ],
          Flexible(
            child: Text(
              paid
                  ? 'Lunas • ${Fmt.dateShort(bill.paidAt!)}'
                  : BillText.reminderBadge(bill.daysUntilDue),
              style: AppText.labelMd(paid
                  ? AppColors.onSuccessContainer
                  : AppColors.onWarningContainer),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _button() {
    final paid = bill.isPaid;
    return GestureDetector(
      onTap: paid ? null : onMarkPaid,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.sm,
        ),
        decoration: BoxDecoration(
          color: paid ? AppColors.surfaceContainer : AppColors.brandCharcoal,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          paid ? 'Sudah lunas' : 'Tandai lunas',
          style: AppText.labelMd(
            paid ? AppColors.onSurfaceVariant : Colors.white,
          ),
        ),
      ),
    );
  }
}
