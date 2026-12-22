import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../controllers/register_controller.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/auth_page_layout.dart';
import '../widgets/auth_top_bar.dart';
import '../widgets/labeled_text_field.dart';
import '../widgets/password_field.dart';
import '../widgets/primary_pill_button.dart';

class RegisterPage extends GetView<RegisterController> {
  const RegisterPage({super.key});

  void _submit(BuildContext context) {
    FocusScope.of(context).unfocus();
    controller.submit();
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageLayout(
      bodyVerticalPadding: AppSpace.lg,
      header: const AuthTopBar(backLabel: 'Kembali ke halaman masuk'),
      body: GetBuilder<RegisterController>(
        builder: (_) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Buat akun baru',
                style: AppText.displayLgMobile(AppColors.onSurface)),
            const SizedBox(height: AppSpace.xs),
            Text(
              'Mulai catat tagihan rutin dan aktifkan pengingat jatuh tempo.',
              style: AppText.bodyMd(AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpace.lg),
            _buildForm(context),
          ],
        ),
      ),
      footer: AuthFooterLink(
        prompt: 'Sudah punya akun?',
        actionLabel: 'Masuk di sini',
        onTap: () => AppRoutes.replace(AppRoutes.login),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LabeledTextField(
              label: 'Nama lengkap',
              controller: controller.nameController,
              hint: 'Contoh: Nadia Kusuma',
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              validator: controller.validateName,
            ),
            const SizedBox(height: AppSpace.md),
            LabeledTextField(
              label: 'Email',
              controller: controller.emailController,
              hint: 'nama@email.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: controller.validateEmail,
            ),
            const SizedBox(height: AppSpace.md),
            PasswordField(
              label: 'Kata sandi',
              controller: controller.passwordController,
              hint: 'Minimal 8 karakter',
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              validator: controller.validatePassword,
            ),
            const SizedBox(height: AppSpace.md),
            PasswordField(
              label: 'Konfirmasi kata sandi',
              controller: controller.confirmController,
              hint: 'Ulangi kata sandi',
              textInputAction: TextInputAction.done,
              validator: controller.validateConfirm,
              onSubmitted: (_) => _submit(context),
            ),
            if (controller.error != null) ...[
              const SizedBox(height: AppSpace.sm),
              Text(controller.error!, style: AppText.bodySm(AppColors.error)),
            ],
            const SizedBox(height: AppSpace.lg),
            PrimaryPillButton(
              label: 'Daftar akun',
              loading: controller.submitting,
              onPressed: () => _submit(context),
            ),
          ],
        ),
      ),
    );
  }
}
