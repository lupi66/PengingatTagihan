import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../controllers/home_controller.dart';

class BillFilterChips extends StatelessWidget {
  const BillFilterChips({
    super.key,
    required this.filter,
    required this.periodLabel,
    required this.unpaidCount,
    required this.paidCount,
    required this.onChanged,
  });

  final DashFilter filter;
  final String periodLabel;
  final int unpaidCount;
  final int paidCount;
  final ValueChanged<DashFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _chip(periodLabel, DashFilter.all),
          _chip('Belum bayar ($unpaidCount)', DashFilter.unpaid),
          _chip('Lunas ($paidCount)', DashFilter.paid),
        ],
      ),
    );
  }

  Widget _chip(String label, DashFilter value) {
    final selected = filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpace.sm),
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          onTap: () => onChanged(value),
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
