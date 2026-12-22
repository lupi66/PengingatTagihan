import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../controllers/riwayat_controller.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/back_header.dart';
import '../widgets/data_state_view.dart';
import '../widgets/paid_summary_card.dart';
import '../widgets/payment_history_tile.dart';
import '../widgets/period_chips.dart';

class RiwayatPembayaranPage extends GetView<RiwayatController> {
  const RiwayatPembayaranPage({super.key});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: GetBuilder<RiwayatController>(
              builder: (_) {
                final data = controller.data;
                return SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const BackHeader(
                        subtitle: 'Catatan transaksi selesai',
                        title: 'Riwayat pembayaran',
                        backLabel: 'Kembali ke laporan bulanan',
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.pageMargin,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PeriodChips(
                              labels: controller.periods,
                              selectedIndex: controller.selectedIndex,
                              onChanged: controller.selectPeriod,
                            ),
                            const SizedBox(height: AppSpace.xl),
                            if (controller.isLoading || controller.hasError)
                              DataStateView(
                                  state: controller,
                                  child: const SizedBox.shrink())
                            else if (data == null)
                              const _EmptyState()
                            else ...[
                              PaidSummaryCard(period: data),
                              const SizedBox(height: AppSpace.xl),
                              for (final item in data.payments) ...[
                                PaymentHistoryTile(item: item),
                                const SizedBox(height: AppSpace.sm),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
      // Tab "Reports" tetap aktif (sama seperti desain); mengetuknya
      // kembali ke halaman Laporan Bulanan.
      bottomNavigationBar: AppBottomNav(
        currentRoute: AppRoutes.reports,
        onActiveTap: AppRoutes.back,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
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
          const Icon(Icons.history, size: 28, color: AppColors.onSurfaceVariant),
          const SizedBox(height: AppSpace.sm),
          Text('Belum ada data',
              style: AppText.titleMd(AppColors.onSurface)),
          Text('Riwayat untuk periode ini belum tersedia.',
              textAlign: TextAlign.center,
              style: AppText.bodySm(AppColors.onSurfaceVariant)),
        ],
      ),
    );
  }
}
