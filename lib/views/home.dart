import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/utils/bill_text.dart';
import '../controllers/home_controller.dart';
import '../models/bill.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_header.dart';
import '../widgets/bill_card.dart';
import '../widgets/bill_filter_chips.dart';
import '../widgets/bill_reminder_card.dart';
import '../widgets/data_state_view.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/hero_total_card.dart';
import '../widgets/section_header.dart';
import '../widgets/summary_stat_card.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: GetBuilder<HomeController>(
              builder: (_) => SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppHeader(
                      subtitle: controller.todayLabel,
                      title: controller.greeting,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.pageMargin,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DataStateView(
                            state: controller,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSummary(context),
                                const SizedBox(height: AppSpace.xl),
                                _buildBillList(context),
                              ],
                            ),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => AppRoutes.open(AppRoutes.addBill),
        tooltip: 'Tambah tagihan baru',
        backgroundColor: AppColors.brandCharcoal,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 26),
      ),
      bottomNavigationBar: const AppBottomNav(currentRoute: AppRoutes.home),
    );
  }

  Widget _buildSummary(BuildContext context) {
    final summary = controller.summary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Ringkasan tagihan',
          actionLabel: 'Lihat semua',
          onAction: () => AppRoutes.switchTab(AppRoutes.bills),
        ),
        const SizedBox(height: AppSpace.md),
        BillFilterChips(
          filter: controller.filter,
          periodLabel: controller.periodLabel,
          unpaidCount: summary.unpaidCount,
          paidCount: summary.paidCount,
          onChanged: controller.setFilter,
        ),
        const SizedBox(height: AppSpace.md),
        HeroTotalCard(
          summary: summary,
          onOpenReport: () => AppRoutes.switchTab(AppRoutes.reports),
        ),
        const SizedBox(height: AppSpace.md),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SummaryStatCard(
                  label: 'Belum dibayar',
                  count: '${summary.unpaidCount}',
                  amount: summary.unpaidAmount,
                  icon: Icons.schedule,
                  highlighted: true,
                  onTap: () => controller.setFilter(DashFilter.unpaid),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: SummaryStatCard(
                  label: 'Sudah dibayar',
                  count: '${summary.paidCount}',
                  amount: summary.paidAmount,
                  icon: Icons.check,
                  highlighted: false,
                  onTap: () => controller.setFilter(DashFilter.paid),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBillList(BuildContext context) {
    final bills = controller.visibleBills;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: controller.listHeading,
          actionLabel: 'Lihat semua',
          pill: true,
          onAction: () => AppRoutes.switchTab(AppRoutes.bills),
        ),
        const SizedBox(height: AppSpace.md),
        if (bills.isEmpty)
          EmptyStateCard(
            icon: Icons.receipt_long_outlined,
            title: controller.repo.bills.isEmpty
                ? 'Belum ada tagihan'
                : 'Tidak ada tagihan di sini',
            message: controller.repo.bills.isEmpty
                ? 'Tambahkan tagihan pertamamu, misalnya listrik atau WiFi.'
                : 'Tagihan untuk filter ini akan muncul di sini.',
            actionLabel:
                controller.repo.bills.isEmpty ? 'Tambah tagihan' : null,
            onAction: () => AppRoutes.open(AppRoutes.addBill),
          )
        else
          for (final bill in bills) ...[
            _buildBill(context, bill),
            const SizedBox(height: AppSpace.md),
          ],
      ],
    );
  }

  Widget _buildBill(BuildContext context, Bill bill) {
    void openDetail() =>
        AppRoutes.open(AppRoutes.billDetail, arguments: bill.id);

    if (controller.showsReminderCard(bill)) {
      return BillReminderCard(
        bill: bill,
        subtitle: BillText.homeSubtitle(bill),
        onMarkPaid: () => controller.markPaid(bill.id),
        onTap: openDetail,
      );
    }

    final days = bill.daysUntilDue;
    return BillCard(
      bill: bill,
      subtitle: BillText.homeSubtitle(bill),
      statusLabel: bill.isPaid ? 'Lunas' : BillText.countdown(days),
      statusColor:
          bill.isPaid ? AppColors.success : BillText.countdownColor(days),
      onTap: openDetail,
    );
  }
}
