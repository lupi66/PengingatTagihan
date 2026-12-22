import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';

/// Chip pill. Terpilih = lime. Tidak terpilih = putih berbingkai
/// ([bordered] true) atau abu muda tanpa bingkai ([bordered] false).
class PillChip extends StatelessWidget {
  const PillChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.bordered = true,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    if (selected) {
      bg = AppColors.brandLime;
    } else if (bordered) {
      bg = AppColors.surfaceContainerLowest;
    } else {
      bg = AppColors.surfaceContainerLow;
    }

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.sm,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            border: (!selected && bordered)
                ? Border.all(color: AppColors.outlineVariant)
                : null,
          ),
          child: Text(
            label,
            style: AppText.labelMd(
              selected ? AppColors.brandCharcoal : AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
