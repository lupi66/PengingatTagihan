import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';

/// Input teks berlabel (label di atas, kotak outline radius 16).
class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onSubmitted,
    this.autofillHints,
    this.obscureText = false,
    this.suffix,
    this.prefixLabel,
    this.readOnly = false,
    this.onTap,
    this.minLines,
    this.maxLines = 1,
    this.inputFormatters,
    this.textStyle,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final bool obscureText;
  final Widget? suffix;

  /// Teks tetap di kiri kolom, mis. "Rp".
  final String? prefixLabel;
  final bool readOnly;
  final VoidCallback? onTap;
  final int? minLines;
  final int maxLines;
  final List<TextInputFormatter>? inputFormatters;
  final TextStyle? textStyle;

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final prefix = prefixLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.labelMd(AppColors.onSurface)),
        const SizedBox(height: AppSpace.xs),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          validator: validator,
          onFieldSubmitted: onSubmitted,
          autofillHints: autofillHints,
          obscureText: obscureText,
          readOnly: readOnly,
          onTap: onTap,
          minLines: obscureText ? 1 : minLines,
          maxLines: obscureText ? 1 : maxLines,
          inputFormatters: inputFormatters,
          style: textStyle ?? AppText.bodyMd(AppColors.onSurface),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppText.bodyMd(AppColors.onSurfaceVariant),
            suffixIcon: suffix,
            prefixIcon: prefix == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(
                        left: AppSpace.lg, right: AppSpace.sm),
                    child: Text(prefix,
                        style: AppText.labelLg(AppColors.onSurfaceVariant)),
                  ),
            prefixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
            filled: true,
            fillColor: AppColors.surfaceContainerLowest,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.md,
            ),
            border: _border(AppColors.outlineVariant),
            enabledBorder: _border(AppColors.outlineVariant),
            focusedBorder: _border(AppColors.primary, 2),
            errorBorder: _border(AppColors.error),
            focusedErrorBorder: _border(AppColors.error, 2),
            errorStyle: AppText.bodySm(AppColors.error),
          ),
        ),
      ],
    );
  }
}
