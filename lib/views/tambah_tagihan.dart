import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../controllers/add_bill_controller.dart';
import '../models/bill_category.dart';
import '../widgets/back_header.dart';
import '../widgets/labeled_text_field.dart';
import '../widgets/pill_button.dart';
import '../widgets/pill_chip.dart';
import '../widgets/settings_switch_tile.dart';

/// Form tambah tagihan. Jika dibuka dengan arguments = id tagihan (String),
/// berubah menjadi mode "Ubah tagihan" dengan data terisi.
class TambahTagihanPage extends GetView<AddBillController> {
  const TambahTagihanPage({super.key});

  Future<void> _pickDate(BuildContext context) async {
    final c = controller;
    final picked = await showDatePicker(
      context: context,
      initialDate: c.dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) c.setDueDate(picked);
  }

  Future<void> _save(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final c = controller;
    final bill = await c.submit();
    if (bill == null) return;
    AppRoutes.back();
    Get.snackbar(
      c.isEdit ? 'Perubahan disimpan' : 'Tagihan ditambahkan',
      c.isEdit ? bill.title : '${bill.title} masuk ke daftar tagihan.',
      snackPosition: SnackPosition.BOTTOM,
    );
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
            child: GetBuilder<AddBillController>(
              builder: (_) => SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: AppSpace.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BackHeader(
                      subtitle: 'Kelola tagihan',
                      title: controller.isEdit ? 'Ubah tagihan' : 'Tambah tagihan',
                      backLabel: 'Kembali',
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.pageMargin,
                      ),
                      child: Form(
                        key: controller.formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildMainCard(context, controller),
                            const SizedBox(height: AppSpace.lg),
                            _buildReminderCard(controller),
                            const SizedBox(height: AppSpace.lg),
                            if (controller.error != null) ...[
                              Text(controller.error!,
                                  style: AppText.bodySm(AppColors.error)),
                              const SizedBox(height: AppSpace.md),
                            ],
                            PillButton(
                              label: controller.saving
                                  ? 'Menyimpan...'
                                  : 'Simpan tagihan',
                              icon: Icons.check,
                              background: AppColors.brandCharcoal,
                              foreground: Colors.white,
                              onPressed: controller.saving
                                  ? null
                                  : () => _save(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration get _cardDecoration => BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.outlineVariant),
      );

  Widget _buildMainCard(BuildContext context, AddBillController c) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LabeledTextField(
            label: 'Nama tagihan',
            controller: c.nameController,
            hint: 'Contoh: WiFi IndiHome 50Mbps',
            textInputAction: TextInputAction.next,
            validator: AddBillController.validateName,
          ),
          const SizedBox(height: AppSpace.lg),
          Text('Kategori tagihan', style: AppText.labelMd(AppColors.onSurface)),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final cat in BillCategory.values)
                PillChip(
                  label: cat.label,
                  selected: c.category == cat,
                  bordered: false,
                  onTap: () => c.setCategory(cat),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          LabeledTextField(
            label: 'Nominal pembayaran',
            controller: c.amountController,
            hint: '385000',
            prefixLabel: 'Rp',
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textStyle: AppText.titleMdNumber(AppColors.onSurface),
            validator: AddBillController.validateAmount,
          ),
          const SizedBox(height: AppSpace.lg),
          LabeledTextField(
            label: 'Tanggal jatuh tempo',
            controller: c.dateController,
            readOnly: true,
            onTap: () => _pickDate(context),
            validator: AddBillController.validateDate,
            suffix: const Icon(Icons.calendar_today_outlined,
                size: 18, color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard(AddBillController c) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingsSwitchTile(
            icon: Icons.notifications_active_outlined,
            title: 'Aktifkan pengingat',
            subtitle: 'Notifikasi H-3 dan pada hari jatuh tempo (09:00)',
            value: c.reminder,
            onChanged: c.setReminder,
            iconBackground: AppColors.brandLavender,
            iconColor: AppColors.brandCharcoal,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: AppSpace.lg),
          LabeledTextField(
            label: 'Catatan tambahan (opsional)',
            controller: c.notesController,
            hint: 'Contoh: Nomor pelanggan 1223900481',
            minLines: 3,
            maxLines: 6,
            keyboardType: TextInputType.multiline,
          ),
        ],
      ),
    );
  }
}
