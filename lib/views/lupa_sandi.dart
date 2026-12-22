import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../controllers/lupa_sandi_controller.dart';
import '../widgets/auth_top_bar.dart';
import '../widgets/labeled_text_field.dart';
import '../widgets/primary_pill_button.dart';

class LupaSandiPage extends GetView<LupaSandiController> {
  const LupaSandiPage({super.key});

  void _submit(BuildContext context) {
    FocusScope.of(context).unfocus();
    controller.submit();
  }

  /// Kembali ke Login: pop jika ada halaman sebelumnya, kalau tidak buka rute.
  void _backToLogin() {
    if (Get.key.currentState?.canPop() ?? false) {
      AppRoutes.back();
    } else {
      AppRoutes.offAll(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.pageMargin,
                      vertical: AppSpace.xl,
                    ),
                    child: GetBuilder<LupaSandiController>(
                      builder: (_) => Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              const AuthTopBar(
                                backLabel: 'Kembali ke halaman masuk',
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpace.xl,
                                ),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 240),
                                  child: controller.sent
                                      ? _buildSentState()
                                      : _buildFormState(context),
                                ),
                              ),
                            ],
                          ),
                          _buildFooter(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── State 1: form minta tautan reset ──

  Widget _buildFormState(BuildContext context) {
    return Column(
      key: const ValueKey('form'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.brandLavender,
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          child: const Icon(Icons.lock_reset,
              size: 24, color: AppColors.brandCharcoal),
        ),
        const SizedBox(height: AppSpace.sm),
        Text('Lupa kata sandi?',
            style: AppText.displayLgMobile(AppColors.onSurface)),
        const SizedBox(height: AppSpace.sm),
        Text(
          'Masukkan email akun MoneyMate Anda dan kami akan mengirimkan '
          'tautan untuk mengatur ulang kata sandi.',
          style: AppText.bodyMd(AppColors.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpace.xl),
        Container(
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
                  label: 'Email terdaftar',
                  controller: controller.emailController,
                  hint: 'nama@email.com',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.email],
                  validator: LupaSandiController.validateEmail,
                  onSubmitted: (_) => _submit(context),
                ),
                if (controller.error != null) ...[
                  const SizedBox(height: AppSpace.sm),
                  Text(controller.error!,
                      style: AppText.bodySm(AppColors.error)),
                ],
                const SizedBox(height: AppSpace.lg),
                PrimaryPillButton(
                  label: 'Kirim tautan reset',
                  loading: controller.submitting,
                  onPressed: () => _submit(context),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── State 2: tautan terkirim ──

  Widget _buildSentState() {
    return Container(
      key: const ValueKey('sent'),
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.brandLime,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.mark_email_read_outlined,
                size: 28, color: AppColors.brandCharcoal),
          ),
          const SizedBox(height: AppSpace.lg),
          Text('Tautan reset terkirim',
              textAlign: TextAlign.center,
              style: AppText.headlineMd(AppColors.onSurface)),
          const SizedBox(height: AppSpace.xs),
          Text.rich(
            TextSpan(
              style: AppText.bodyMd(AppColors.onSurfaceVariant),
              children: [
                const TextSpan(
                  text: 'Kami telah mengirimkan instruksi pengaturan ulang '
                      'kata sandi ke ',
                ),
                TextSpan(
                  text: controller.sentEmail,
                  style: AppText.bodyMd(AppColors.onSurface),
                ),
                const TextSpan(text: '.'),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpace.lg),
          SizedBox(
            width: double.infinity,
            child: Material(
              color: AppColors.brandCharcoal,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: _backToLogin,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.xl,
                    vertical: AppSpace.md,
                  ),
                  child: Center(
                    child: Text('Kembali ke halaman masuk',
                        style: AppText.labelLg(Colors.white)),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          GestureDetector(
            onTap: controller.reset,
            child: Text('Gunakan email lain',
                style: AppText.labelMd(AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpace.xs,
      children: [
        Text('Ingat kata sandi Anda?',
            style: AppText.bodyMd(AppColors.onSurfaceVariant)),
        GestureDetector(
          onTap: _backToLogin,
          child:
              Text('Masuk sekarang', style: AppText.labelLg(AppColors.primary)),
        ),
      ],
    );
  }
}
