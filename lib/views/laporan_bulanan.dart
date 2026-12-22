import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../controllers/laporan_controller.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_header.dart';
import '../widgets/category_spending_card.dart';
import '../widgets/data_state_view.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/month_picker_dialog.dart';
import '../widgets/payment_history_tile.dart';
import '../widgets/period_selector.dart';
import '../widgets/report_stat_row.dart';
import '../widgets/section_header.dart';

class LaporanBulananPage extends GetView<LaporanController> {
  const LaporanBulananPage({super.key});

  Future<void> _pickMonth(BuildContext context) async {
    final picked = await showMonthPickerDialog(
      context: context,
      year: controller.year,
      month: controller.month,
    );
    if (picked != null) controller.select(picked.year, picked.month);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: GetBuilder<LaporanController>(
              builder: (_) => SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppHeader(
                      subtitle: 'Ringkasan pengeluaran',
                      title: 'Laporan bulanan',
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.pageMargin,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PeriodSelector(
                            label: controller.monthLabel,
                            onPrevious: controller.canGoPrevious
                                ? () => controller.step(-1)
                                : null,
                            onNext: controller.canGoNext
                                ? () => controller.step(1)
                                : null,
                            onPick: () => _pickMonth(context),
                          ),
                          const SizedBox(height: AppSpace.xl),
                          DataStateView(
                            state: controller,
                            child: _buildReport(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar:
          const AppBottomNav(currentRoute: AppRoutes.reports),
    );
  }

  Widget _buildReport() {
    final history = controller.history;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Statistik pembayaran',
            style: AppText.headlineSm(AppColors.onSurface)),
        const SizedBox(height: AppSpace.md),
        ReportStatRow(stats: controller.stats),
        const SizedBox(height: AppSpace.xl),
        CategorySpendingCard(
          subtitle: controller.categorySubtitle,
          categories: controller.categories,
        ),
        const SizedBox(height: AppSpace.xl),
        SectionHeader(
          title: 'Riwayat pembayaran',
          actionLabel: 'Lihat semua (${controller.paidCount})',
          onAction: () => AppRoutes.open(AppRoutes.history),
        ),
        const SizedBox(height: AppSpace.md),
        if (history.isEmpty)
          const EmptyStateCard(
            icon: Icons.history,
            title: 'Belum ada pembayaran',
            message: 'Tagihan yang ditandai lunas akan tercatat di sini.',
          )
        else
          for (final item in history) ...[
            PaymentHistoryTile(item: item),
            const SizedBox(height: AppSpace.sm),
          ],
      ],
    );
  }
}
