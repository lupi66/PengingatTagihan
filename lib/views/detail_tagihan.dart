import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../app/utils/formatters.dart';
import '../controllers/detail_tagihan_controller.dart';
import '../models/bill.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/back_header.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/data_state_view.dart';
import '../widgets/divided_card.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/info_row.dart';
import '../widgets/pill_button.dart';

/// Detail satu tagihan. Dibuka dengan arguments = id tagihan (String).
class DetailTagihanPage extends GetView<DetailTagihanController> {
  const DetailTagihanPage({super.key});

  Future<void> _confirmPay(BuildContext context, Bill bill) async {
    final ok = await showConfirmDialog(
      context: context,
      icon: Icons.check_circle_outline,
      iconBackground: AppColors.brandLime,
      iconColor: AppColors.brandCharcoal,
      title: 'Konfirmasi pembayaran',
      message: 'Tandai ${bill.title} (${bill.amountLabel}) sebagai lunas?',
      confirmLabel: 'Ya, lunas',
      confirmBackground: AppColors.brandCharcoal,
      confirmForeground: Colors.white,
    );
    if (ok) await controller.markPaid();
  }

  Future<void> _confirmDelete(BuildContext context, Bill bill) async {
    final ok = await showConfirmDialog(
      context: context,
      icon: Icons.delete_outline,
      iconBackground: AppColors.errorContainer,
      iconColor: AppColors.onErrorContainer,
      title: 'Hapus tagihan ini?',
      message: 'Tagihan ${bill.title} akan dihapus permanen dari daftar.',
      confirmLabel: 'Ya, hapus',
      confirmBackground: AppColors.error,
      confirmForeground: Colors.white,
    );
    if (!ok) return;
    await controller.delete();
    AppRoutes.back();
    Get.snackbar('Tagihan dihapus', '${bill.title} sudah dihapus.',
        snackPosition: SnackPosition.BOTTOM);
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
            child: GetBuilder<DetailTagihanController>(
              builder: (_) {
                final bill = controller.bill;
                return SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: AppSpace.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BackHeader(
                        title: 'Detail tagihan',
                        backLabel: 'Kembali ke daftar tagihan',
                        trailing: bill == null ? null : _editButton(bill),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.pageMargin,
                        ),
                        child: DataStateView(
                          state: controller,
                          child: bill == null
                              ? const EmptyStateCard(
                                  icon: Icons.search_off,
                                  title: 'Tagihan tidak ditemukan',
                                  message:
                                      'Tagihan ini mungkin sudah dihapus.',
                                )
                              : _buildBody(context, bill),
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
      bottomNavigationBar: AppBottomNav(
        currentRoute: AppRoutes.bills,
        onActiveTap: AppRoutes.back,
      ),
    );
  }

  Widget _editButton(Bill bill) {
    return Semantics(
      label: 'Ubah tagihan',
      button: true,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () =>
            AppRoutes.open(AppRoutes.addBill, arguments: bill.id),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surfaceContainerLowest,
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: const Icon(Icons.edit_outlined,
              size: 20, color: AppColors.onSurface),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, Bill bill) {
    final paid = bill.isPaid;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHero(bill),
        const SizedBox(height: AppSpace.xl),
        DividedCard(
          children: [
            InfoRow(label: 'Jatuh tempo', value: Fmt.dateShort(bill.dueDate)),
            InfoRow(
              label: 'Pengingat otomatis',
              value: bill.reminderEnabled ? 'Aktif (H-3 & hari H)' : 'Nonaktif',
              valueStyle: AppText.labelLg(bill.reminderEnabled
                  ? AppColors.primary
                  : AppColors.onSurfaceVariant),
            ),
            InfoRow(
              label: 'Tanggal bayar',
              value: paid ? Fmt.dateShort(bill.paidAt!) : '—',
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Catatan',
                      style: AppText.bodyMd(AppColors.onSurfaceVariant)),
                  const SizedBox(height: AppSpace.xs),
                  Text(bill.notes.isEmpty ? '—' : bill.notes,
                      style: AppText.bodyMd(AppColors.onSurface)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.xl),
        PillButton(
          label: paid ? 'Batalkan status lunas' : 'Tandai sudah dibayar',
          icon: Icons.check_circle_outline,
          background: AppColors.brandCharcoal,
          foreground: Colors.white,
          onPressed: () =>
              paid ? controller.markUnpaid() : _confirmPay(context, bill),
        ),
        const SizedBox(height: AppSpace.md),
        Row(
          children: [
            Expanded(
              child: PillButton(
                label: 'Ubah',
                icon: Icons.edit_outlined,
                compact: true,
                background: AppColors.brandLavender,
                foreground: AppColors.brandCharcoal,
                onPressed: () => AppRoutes.open(AppRoutes.addBill,
                    arguments: bill.id),
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: PillButton(
                label: 'Hapus',
                icon: Icons.delete_outline,
                compact: true,
                background: AppColors.errorContainer,
                foreground: AppColors.onErrorContainer,
                onPressed: () => _confirmDelete(context, bill),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHero(Bill bill) {
    final paid = bill.isPaid;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: AppColors.brandCobalt,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.brandLime,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(bill.icon, size: 24, color: AppColors.brandCharcoal),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bill.title, style: AppText.headlineMd(Colors.white)),
                    Text('Kategori: ${bill.category.label}',
                        style: AppText.bodySm(Colors.white)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nominal tagihan',
                        style: AppText.labelMd(Colors.white)),
                    Text(bill.amountLabel,
                        style: AppText.displayLgMobile(Colors.white)),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.md,
                  vertical: AppSpace.xs,
                ),
                decoration: BoxDecoration(
                  color: paid
                      ? AppColors.successContainer
                      : AppColors.warningContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  paid ? 'Lunas' : 'Belum dibayar',
                  style: AppText.labelMd(paid
                      ? AppColors.onSuccessContainer
                      : AppColors.onWarningContainer),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
