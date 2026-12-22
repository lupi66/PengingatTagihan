import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';

/// Judul seksi + aksi kanan (tautan teks, atau pill jika [pill] true).
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.pill = false,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool pill;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(title, style: AppText.headlineSm(AppColors.onSurface)),
        ),
        if (label != null) ...[
          const SizedBox(width: AppSpace.sm),
          GestureDetector(
            onTap: onAction,
            child: pill
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.md,
                      vertical: AppSpace.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child:
                        Text(label, style: AppText.labelMd(AppColors.onSurface)),
                  )
                : Text(label, style: AppText.labelMd(AppColors.primary)),
          ),
        ],
      ],
    );
  }
}
