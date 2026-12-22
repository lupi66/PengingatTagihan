import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../app/utils/formatters.dart';
import '../models/bill.dart';

/// Satu pengingat jatuh tempo. Tampilan mengikuti sisa hari:
/// ≤1 hari = peringatan (oranye), ≤3 hari = lavender, lainnya = abu.
class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.bill, required this.onTap});

  final Bill bill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final days = bill.daysUntilDue;

    final Color bg;
    final Color fg;
    final IconData icon;
    if (days <= 1) {
      bg = AppColors.warningContainer;
      fg = AppColors.onWarningContainer;
      icon = Icons.notifications_active_outlined;
    } else if (days <= 3) {
      bg = AppColors.brandLavender;
      fg = AppColors.brandCharcoal;
      icon = bill.icon;
    } else {
      bg = AppColors.surfaceContainer;
      fg = AppColors.onSurface;
      icon = bill.icon;
    }

    final String badge;
    final Color badgeColor;
    if (days < 0) {
      badge = 'Terlambat';
      badgeColor = AppColors.warning;
    } else if (days == 0) {
      badge = 'Hari ini';
      badgeColor = AppColors.warning;
    } else if (days == 1) {
      badge = 'Besok';
      badgeColor = AppColors.warning;
    } else {
      badge = 'H-$days';
      badgeColor = days <= 3 ? AppColors.primary : AppColors.onSurfaceVariant;
    }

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(icon, size: 22, color: fg),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(bill.title,
                              style: AppText.titleMd(AppColors.onSurface),
                              overflow: TextOverflow.ellipsis),
                        ),
                        const SizedBox(width: AppSpace.sm),
                        Text(badge, style: AppText.labelMd(badgeColor)),
                      ],
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      'Jatuh tempo ${Fmt.dateShort(bill.dueDate)} • '
                      'Nominal ${bill.amountLabel}',
                      style: AppText.bodySm(AppColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
