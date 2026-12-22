import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../models/payment_history.dart';

class PaymentHistoryTile extends StatelessWidget {
  const PaymentHistoryTile({super.key, required this.item});

  final PaymentHistory item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.successContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(item.icon,
                size: 20, color: AppColors.onSuccessContainer),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title,
                    style: AppText.titleMd(AppColors.onSurface),
                    overflow: TextOverflow.ellipsis),
                Text(item.date,
                    style: AppText.bodySm(AppColors.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Text(item.amount, style: AppText.titleMdNumber(AppColors.onSurface)),
        ],
      ),
    );
  }
}
