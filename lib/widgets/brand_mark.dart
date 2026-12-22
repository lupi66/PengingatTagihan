import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';

/// Logo kecil: kotak lavender + teks "MoneyMate".
class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.brandLavender,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: const Icon(Icons.account_balance_wallet_outlined,
              size: 20, color: AppColors.brandCharcoal),
        ),
        const SizedBox(width: AppSpace.sm),
        Text('MoneyMate', style: AppText.headlineSm(AppColors.onSurface)),
      ],
    );
  }
}
