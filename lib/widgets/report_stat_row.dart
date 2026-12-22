import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../app/utils/formatters.dart';
import '../models/month_stats.dart';

/// Tiga kartu statistik: Terbayar | Belum bayar | Progres.
class ReportStatRow extends StatelessWidget {
  const ReportStatRow({super.key, required this.stats});

  final MonthStats stats;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StatCard(
              label: 'Terbayar', value: Fmt.rupiahCompact(stats.paidAmount)),
          const SizedBox(width: AppSpace.sm),
          _StatCard(
              label: 'Belum bayar',
              value: Fmt.rupiahCompact(stats.unpaidAmount)),
          const SizedBox(width: AppSpace.sm),
          _StatCard(
              label: 'Progres',
              value: '${stats.progressPercent}%',
              highlighted: true),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    this.highlighted = false,
  });

  final String label;
  final String value;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final bg =
        highlighted ? AppColors.brandLime : AppColors.surfaceContainerLow;
    final labelColor =
        highlighted ? AppColors.brandCharcoal : AppColors.onSurfaceVariant;
    final valueColor =
        highlighted ? AppColors.brandCharcoal : AppColors.onSurface;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppText.labelMd(labelColor)),
            const SizedBox(height: AppSpace.xs),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: AppText.titleMdNumber(valueColor)),
            ),
          ],
        ),
      ),
    );
  }
}
