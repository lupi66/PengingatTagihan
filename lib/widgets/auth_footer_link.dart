import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';

/// "Sudah punya akun? **Masuk**" — teks biasa + tautan.
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.prompt,
    required this.actionLabel,
    required this.onTap,
  });

  final String prompt;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpace.xs,
      children: [
        Text(prompt, style: AppText.bodyMd(AppColors.onSurfaceVariant)),
        GestureDetector(
          onTap: onTap,
          child: Text(actionLabel, style: AppText.labelLg(AppColors.primary)),
        ),
      ],
    );
  }
}
