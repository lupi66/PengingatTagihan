import 'package:flutter/material.dart';

import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';

/// Tombol pill dengan ikon opsional di kiri teks.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.background,
    required this.foreground,
    this.icon,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final IconData? icon;

  /// Ikon 18 + jarak kecil (tombol berpasangan Ubah/Hapus).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onPressed,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? AppSpace.lg : AppSpace.xl,
            vertical: AppSpace.md,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: compact ? 18 : 20, color: foreground),
                SizedBox(width: compact ? AppSpace.xs : AppSpace.sm),
              ],
              Flexible(
                child: Text(label,
                    style: AppText.labelLg(foreground),
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
