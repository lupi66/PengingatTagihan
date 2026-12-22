import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../controllers/bills_controller.dart';
import '../models/bill_category.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_header.dart';
import '../widgets/bill_list_card.dart';
import '../widgets/data_state_view.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/pill_chip.dart';
import '../widgets/search_field.dart';

class DaftarTagihanPage extends GetView<BillsController> {
  const DaftarTagihanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: GetBuilder<BillsController>(
              builder: (_) => SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: AppSpace.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppHeader(
                      subtitle: controller.periodLabel,
                      title: 'Daftar tagihan',
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.pageMargin,
                      ),
                      child: DataStateView(
                        state: controller,
                        child: _buildContent(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentRoute: AppRoutes.bills,
        onActiveTap: () {},
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final bills = controller.visible;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SearchField(
          controller: controller.searchController,
          onClear: controller.clearSearch,
          hint: 'Cari listrik, Netflix, WiFi...',
        ),
        const SizedBox(height: AppSpace.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpace.sm),
                child: PillChip(
                  label: 'Semua',
                  selected: controller.category == null,
                  onTap: () => controller.setCategory(null),
                ),
              ),
              for (final cat in BillCategory.values)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpace.sm),
                  child: PillChip(
                    label: cat.label,
                    selected: controller.category == cat,
                    onTap: () => controller.setCategory(cat),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text('${bills.length} tagihan ditampilkan',
                  style: AppText.labelMd(AppColors.onSurfaceVariant)),
            ),
            const SizedBox(width: AppSpace.sm),
            GestureDetector(
              onTap: () => AppRoutes.open(AppRoutes.addBill),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.lg,
                  vertical: AppSpace.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.brandCharcoal,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add, size: 18, color: Colors.white),
                    const SizedBox(width: AppSpace.xs),
                    Text('Tambah tagihan',
                        style: AppText.labelMd(Colors.white)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.lg),
        if (!controller.hasAnyBill)
          EmptyStateCard(
            icon: Icons.receipt_long_outlined,
            title: 'Belum ada tagihan',
            message: 'Catat tagihan rutin seperti listrik, air, WiFi, atau '
                'langganan streaming.',
            actionLabel: 'Tambah tagihan',
            onAction: () => AppRoutes.open(AppRoutes.addBill),
          )
        else if (bills.isEmpty)
          EmptyStateCard(
            icon: Icons.search_off,
            title: 'Tagihan tidak ditemukan',
            message: 'Coba kata kunci lain atau pilih kategori Semua.',
            actionLabel: 'Reset pencarian',
            onAction: controller.resetFilters,
          )
        else
          for (final bill in bills) ...[
            BillListCard(
              bill: bill,
              showFooter: controller.showsFooter(bill),
              onTap: () => AppRoutes.open(AppRoutes.billDetail,
                  arguments: bill.id),
              onToggle: () => controller.toggleStatus(bill),
            ),
            const SizedBox(height: AppSpace.md),
          ],
      ],
    );
  }
}
