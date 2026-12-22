import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';

/// Baris chip periode yang bisa di-scroll horizontal (satu terpilih).
class PeriodChips extends StatelessWidget {
  const PeriodChips({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            _chip(labels[i], selected: i == selectedIndex, index: i),
        ],
      ),
    );
  }

  Widget _chip(String label, {required bool selected, required int index}) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpace.sm),
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          onTap: () => onChanged(index),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.sm,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.brandLime
                  : AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(999),
              border:
                  selected ? null : Border.all(color: AppColors.outlineVariant),
            ),
            child: Text(
              label,
              style: AppText.labelMd(
                selected ? AppColors.brandCharcoal : AppColors.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
