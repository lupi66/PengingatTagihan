import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../app/utils/formatters.dart';

/// Dialog pilih bulan dan tahun (PRD FR-34). Mengembalikan tanggal
/// (hari ke-1 bulan terpilih), atau null jika ditutup tanpa memilih.
Future<DateTime?> showMonthPickerDialog({
  required BuildContext context,
  required int year,
  required int month,
}) {
  return showDialog<DateTime>(
    context: context,
    barrierColor: AppColors.scrim,
    builder: (ctx) => _MonthPicker(year: year, month: month),
  );
}

class _MonthPicker extends StatefulWidget {
  const _MonthPicker({required this.year, required this.month});

  final int year;
  final int month;

  @override
  State<_MonthPicker> createState() => _MonthPickerState();
}

class _MonthPickerState extends State<_MonthPicker> {
  // State lokal tampilan dialog (tahun yang sedang dilihat), bukan logika bisnis.
  late int _viewYear = widget.year;

  @override
  Widget build(BuildContext context) {
    final ctx = context;
    return Dialog(
      backgroundColor: AppColors.surfaceContainerLowest,
      insetPadding: const EdgeInsets.all(AppSpace.pageMargin),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: const BorderSide(color: AppColors.outlineVariant),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 384),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Pilih bulan laporan',
                        style: AppText.headlineSm(AppColors.onSurface)),
                  ),
                  Semantics(
                    label: 'Tutup pilihan bulan',
                    button: true,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.pop(ctx),
                      child: const SizedBox(
                        width: 32,
                        height: 32,
                        child: Icon(Icons.close,
                            size: 20, color: AppColors.onSurface),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: 'Tahun sebelumnya',
                    onPressed: () => setState(() => _viewYear--),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text('$_viewYear',
                      style: AppText.titleMd(AppColors.onSurface)),
                  IconButton(
                    tooltip: 'Tahun berikutnya',
                    onPressed: () => setState(() => _viewYear++),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.sm),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: AppSpace.sm,
                crossAxisSpacing: AppSpace.sm,
                childAspectRatio: 2.4,
                children: [
                  for (var i = 0; i < 12; i++)
                    _MonthOption(
                      label: Fmt.monthShort[i],
                      selected:
                          _viewYear == widget.year && i + 1 == widget.month,
                      onTap: () =>
                          Navigator.pop(ctx, DateTime(_viewYear, i + 1)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthOption extends StatelessWidget {
  const _MonthOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color:
              selected ? AppColors.brandLime : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: AppText.labelMd(
            selected ? AppColors.brandCharcoal : AppColors.onSurface,
          ),
        ),
      ),
    );
  }
}
