import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../app/utils/formatters.dart';
import '../models/category_spend.dart';

/// Kartu "Pengeluaran per kategori": grafik donat + bar per kategori
/// (PRD FR-33).
class CategorySpendingCard extends StatelessWidget {
  const CategorySpendingCard({
    super.key,
    required this.subtitle,
    required this.categories,
  });

  final String subtitle;
  final List<CategorySpend> categories;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Pengeluaran per kategori',
                        style: AppText.headlineSm(AppColors.onSurface)),
                    Text(subtitle,
                        style: AppText.bodySm(AppColors.onSurfaceVariant)),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.brandLavender,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.pie_chart_outline,
                    size: 18, color: AppColors.brandCharcoal),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          if (categories.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.lg),
              child: Center(
                child: Text('Belum ada data untuk bulan ini.',
                    style: AppText.bodySm(AppColors.onSurfaceVariant)),
              ),
            )
          else ...[
            SizedBox(
              height: 160,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 44,
                  sections: [
                    for (final c in categories)
                      PieChartSectionData(
                        value: c.amount.toDouble(),
                        color: c.color,
                        radius: 30,
                        title: c.percent >= 8 ? '${c.percent}%' : '',
                        titleStyle: AppText.labelMd(
                          c.color.computeLuminance() > 0.5
                              ? AppColors.brandCharcoal
                              : Colors.white,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            for (var i = 0; i < categories.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpace.md),
              _CategoryBar(category: categories[i]),
            ],
          ],
        ],
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.category});

  final CategorySpend category;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(right: AppSpace.sm),
              decoration:
                  BoxDecoration(color: category.color, shape: BoxShape.circle),
            ),
            Expanded(
              child: Text(category.name,
                  style: AppText.labelMd(AppColors.onSurface),
                  overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: AppSpace.sm),
            Text('${Fmt.rupiah(category.amount)} (${category.percent}%)',
                style: AppText.labelMd(AppColors.onSurface)),
          ],
        ),
        const SizedBox(height: AppSpace.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 12,
            width: double.infinity,
            color: AppColors.surfaceContainerLow,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: (category.percent / 100).clamp(0.0, 1.0),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: category.color,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
