import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import 'brand_mark.dart';

/// Bar atas halaman Auth: tombol kembali (kiri) + logo (kanan).
class AuthTopBar extends StatelessWidget {
  const AuthTopBar({
    super.key,
    this.backLabel = 'Kembali',
    this.onBack,
  });

  final String backLabel;

  /// Default: Navigator.maybePop.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Semantics(
          label: backLabel,
          button: true,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onBack ?? () => Navigator.of(context).maybePop(),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surfaceContainerLowest,
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: const Icon(Icons.arrow_back,
                  size: 20, color: AppColors.onSurface),
            ),
          ),
        ),
        const BrandMark(),
      ],
    );
  }
}
