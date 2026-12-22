import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';

/// Pill pemilih bulan: ‹  [kalender] Desember 2026 ▾  ›
class PeriodSelector extends StatelessWidget {
  const PeriodSelector({
    super.key,
    required this.label,
    required this.onPrevious,
    required this.onNext,
    required this.onPick,
  });

  final String label;

  /// null = tombol nonaktif.
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.xs),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _arrow(Icons.chevron_left, 'Bulan sebelumnya', onPrevious),
          InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onPick,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.md,
                vertical: AppSpace.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_month,
                      size: 18, color: AppColors.primary),
                  const SizedBox(width: AppSpace.xs),
                  Text(label, style: AppText.labelLg(AppColors.onSurface)),
                  const SizedBox(width: AppSpace.xs),
                  const Icon(Icons.expand_more,
                      size: 16, color: AppColors.onSurfaceVariant),
                ],
              ),
            ),
          ),
          _arrow(Icons.chevron_right, 'Bulan berikutnya', onNext),
        ],
      ),
    );
  }

  Widget _arrow(IconData icon, String semanticLabel, VoidCallback? onTap) {
    return Semantics(
      label: semanticLabel,
      button: true,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icon,
            size: 20,
            color:
                onTap == null ? AppColors.outlineVariant : AppColors.onSurface,
          ),
        ),
      ),
    );
  }
}
