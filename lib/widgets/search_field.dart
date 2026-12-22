import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';

/// Kolom cari berbentuk pill dengan tombol hapus saat ada teks.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.onClear,
    this.hint = 'Cari...',
  });

  final TextEditingController controller;
  final VoidCallback onClear;
  final String hint;

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(999),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        style: AppText.bodyMd(AppColors.onSurface),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppText.bodyMd(AppColors.onSurfaceVariant),
          prefixIcon: const Icon(Icons.search,
              size: 20, color: AppColors.onSurfaceVariant),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Hapus pencarian',
                  onPressed: onClear,
                  icon: const Icon(Icons.close,
                      size: 18, color: AppColors.onSurfaceVariant),
                ),
          filled: true,
          fillColor: AppColors.surfaceContainerLowest,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.md,
          ),
          border: _border(AppColors.outlineVariant),
          enabledBorder: _border(AppColors.outlineVariant),
          focusedBorder: _border(AppColors.primary, 2),
        ),
      ),
    );
  }
}
