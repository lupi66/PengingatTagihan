import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_text.dart';

/// Avatar bulat berisi inisial nama pengguna.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({super.key, required this.initials, this.size = 44});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.brandLime,
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Text(
        initials,
        style: (size >= 56 ? AppText.headlineMd : AppText.labelLg)(
            AppColors.brandCharcoal),
      ),
    );
  }
}
