import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';

/// Kartu keadaan kosong: ikon lavender, judul, pesan, tombol opsional.
class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final action = actionLabel;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.brandLavender,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 24, color: AppColors.brandCharcoal),
          ),
          const SizedBox(height: AppSpace.md),
          Text(title,
              textAlign: TextAlign.center,
              style: AppText.titleMd(AppColors.onSurface)),
          Text(message,
              textAlign: TextAlign.center,
              style: AppText.bodySm(AppColors.onSurfaceVariant)),
          if (action != null) ...[
            const SizedBox(height: AppSpace.md),
            GestureDetector(
              onTap: onAction,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.lg,
                  vertical: AppSpace.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.brandCharcoal,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(action, style: AppText.labelMd(Colors.white)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
