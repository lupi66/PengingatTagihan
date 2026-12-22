import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../controllers/edit_akun_controller.dart';
import '../widgets/back_header.dart';
import '../widgets/labeled_text_field.dart';
import '../widgets/password_field.dart';
import '../widgets/pill_button.dart';

/// Form edit akun: nama, email, dan kata sandi. Dibuka dari halaman Profil.
class EditAkunPage extends GetView<EditAkunController> {
  const EditAkunPage({super.key});

  Future<void> _save(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final message = await controller.submit();
    if (message == null) return;
    AppRoutes.back();
    Get.snackbar('Akun disimpan', message,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5));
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
            child: GetBuilder<EditAkunController>(
              builder: (_) => SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: AppSpace.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BackHeader(
                      subtitle: 'Profil akun',
                      title: 'Edit akun',
                      backLabel: 'Kembali ke profil',
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.pageMargin,
                      ),
                      child: Form(
                        key: controller.formKey,
                        child: _buildForm(context),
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

  Widget _buildForm(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _card('Data diri', [
          LabeledTextField(
            label: 'Nama lengkap',
            controller: controller.nameController,
            hint: 'Contoh: Nadia Kusuma',
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next,
            validator: EditAkunController.validateName,
          ),
          const SizedBox(height: AppSpace.md),
          LabeledTextField(
            label: 'Email',
            controller: controller.emailController,
            hint: 'nama@email.com',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: EditAkunController.validateEmail,
          ),
        ]),
        const SizedBox(height: AppSpace.lg),
        _card('Ganti kata sandi (opsional)', [
          PasswordField(
            label: 'Kata sandi baru',
            controller: controller.newPasswordController,
            hint: 'Kosongkan jika tidak diganti',
            textInputAction: TextInputAction.next,
            validator: EditAkunController.validateNewPassword,
          ),
          const SizedBox(height: AppSpace.md),
          PasswordField(
            label: 'Ulangi kata sandi baru',
            controller: controller.confirmController,
            textInputAction: TextInputAction.done,
            validator: controller.validateConfirm,
          ),
        ]),
        if (controller.needsPassword) ...[
          const SizedBox(height: AppSpace.lg),
          _card('Konfirmasi', [
            Text(
              'Mengganti email atau kata sandi memerlukan internet dan kata '
              'sandi saat ini.',
              style: AppText.bodySm(AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpace.md),
            PasswordField(
              label: 'Kata sandi saat ini',
              controller: controller.currentPasswordController,
              textInputAction: TextInputAction.done,
              validator: EditAkunController.validateCurrentPassword,
            ),
          ]),
        ],
        const SizedBox(height: AppSpace.lg),
        if (controller.error != null) ...[
          Text(controller.error!, style: AppText.bodySm(AppColors.error)),
          const SizedBox(height: AppSpace.md),
        ],
        PillButton(
          label: controller.saving ? 'Menyimpan...' : 'Simpan perubahan',
          icon: Icons.check,
          background: AppColors.brandCharcoal,
          foreground: Colors.white,
          onPressed: controller.saving ? null : () => _save(context),
        ),
      ],
    );
  }

  Widget _card(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.headlineSm(AppColors.onSurface)),
          const SizedBox(height: AppSpace.md),
          ...children,
        ],
      ),
    );
  }
}
