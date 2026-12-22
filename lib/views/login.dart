import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../controllers/login_controller.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/auth_page_layout.dart';
import '../widgets/brand_top_bar.dart';
import '../widgets/labeled_text_field.dart';
import '../widgets/password_field.dart';
import '../widgets/primary_pill_button.dart';

class LoginPage extends GetView<LoginController> {
  const LoginPage({super.key});

  void _submit(BuildContext context) {
    FocusScope.of(context).unfocus();
    controller.submit();
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageLayout(
      header: BrandTopBar(
        trailing: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.md,
            vertical: AppSpace.xs,
          ),
          decoration: BoxDecoration(
            color: AppColors.brandLime,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text('v1.0', style: AppText.labelMd(AppColors.brandCharcoal)),
        ),
      ),
      body: GetBuilder<LoginController>(
        builder: (_) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _circleIcon(Icons.bolt, AppColors.brandLime,
                    AppColors.brandCharcoal),
                const SizedBox(width: AppSpace.sm),
                _circleIcon(Icons.notifications_active_outlined,
                    AppColors.brandCobalt, Colors.white),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            Text('Kendalikan semua tagihan rutinmu',
                style: AppText.displayLgMobile(AppColors.onSurface)),
            const SizedBox(height: AppSpace.sm),
            Text(
              'Masuk untuk memantau jatuh tempo, status lunas, dan ringkasan '
              'pengeluaran bulanan.',
              style: AppText.bodyMd(AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpace.xl),
            _buildForm(context),
          ],
        ),
      ),
      footer: AuthFooterLink(
        prompt: 'Belum punya akun?',
        actionLabel: 'Daftar gratis',
        onTap: () => AppRoutes.replace(AppRoutes.register),
      ),
    );
  }

  Widget _circleIcon(IconData icon, Color bg, Color fg) => Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Icon(icon, size: 18, color: fg),
      );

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
              label: 'Email',
              controller: controller.emailController,
              hint: 'nama@email.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: LoginController.validateEmail,
            ),
            const SizedBox(height: AppSpace.lg),
            PasswordField(
              label: 'Kata sandi',
              controller: controller.passwordController,
              hint: 'Masukkan kata sandi',
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              validator: LoginController.validatePassword,
              onSubmitted: (_) => _submit(context),
            ),
            const SizedBox(height: AppSpace.md),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => AppRoutes.open(AppRoutes.forgotPassword),
                child: Text('Lupa kata sandi?',
                    style: AppText.labelMd(AppColors.primary)),
              ),
            ),
            if (controller.error != null) ...[
              const SizedBox(height: AppSpace.sm),
              Text(controller.error!, style: AppText.bodySm(AppColors.error)),
            ],
            const SizedBox(height: AppSpace.lg),
            PrimaryPillButton(
              label: 'Masuk sekarang',
              loading: controller.submitting,
              onPressed: () => _submit(context),
            ),
          ],
        ),
      ),
    );
  }
}
