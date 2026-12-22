import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';

/// Kartu kecil (Belum dibayar / Sudah dibayar).
/// [highlighted] true = lavender, false = putih berbingkai.
class SummaryStatCard extends StatelessWidget {
  const SummaryStatCard({
    super.key,
    required this.label,
    required this.count,
    required this.amount,
    required this.icon,
    required this.highlighted,
    required this.onTap,
  });

  final String label;
  final String count;
  final String amount;
  final IconData icon;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background =
        highlighted ? AppColors.brandLavender : AppColors.surfaceContainerLowest;
    final foreground =
        highlighted ? AppColors.brandCharcoal : AppColors.onSurface;
    final secondary =
        highlighted ? AppColors.brandCharcoal : AppColors.onSurfaceVariant;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpace.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: highlighted
                ? null
                : Border.all(color: AppColors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(label, style: AppText.labelMd(secondary)),
                  ),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: AppColors.brandLime,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 16, color: AppColors.brandCharcoal),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.md),
              Text(count, style: AppText.headlineLg(foreground, tabular: true)),
              Text(amount, style: AppText.bodySm(secondary)),
            ],
          ),
        ),
      ),
    );
  }
}
