import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';

/// Header halaman dalam: tombol kembali + (subjudul opsional) + judul
/// + widget [trailing] opsional di kanan.
class BackHeader extends StatelessWidget {
  const BackHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.backLabel = 'Kembali',
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    final sub = subtitle;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.pageMargin,
        AppSpace.xl,
        AppSpace.pageMargin,
        AppSpace.md,
      ),
      child: Row(
        children: [
          Semantics(
            label: backLabel,
            button: true,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.of(context).maybePop(),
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
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (sub != null)
                  Text(sub, style: AppText.labelMd(AppColors.onSurfaceVariant)),
                Text(title, style: AppText.headlineLg(AppColors.onSurface)),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpace.md),
            trailing!,
          ],
        ],
      ),
    );
  }
}
