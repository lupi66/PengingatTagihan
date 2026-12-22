import 'package:flutter/material.dart';

import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/auth_page_layout.dart';
import '../widgets/brand_top_bar.dart';
import '../widgets/primary_pill_button.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthPageLayout(
      bodyVerticalPadding: AppSpace.lg,
      header: BrandTopBar(
        trailing: GestureDetector(
          onTap: () => AppRoutes.open(AppRoutes.login),
          child: Text('Lewati', style: AppText.labelMd(AppColors.primary)),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHero(),
          const SizedBox(height: AppSpace.xl),
          _buildPreviewCards(),
          const SizedBox(height: AppSpace.xl),
          _buildStepDots(),
        ],
      ),
      footer: Column(
        children: [
          PrimaryPillButton(
            label: 'Mulai sekarang',
            onPressed: () => AppRoutes.open(AppRoutes.register),
          ),
          const SizedBox(height: AppSpace.md),
          AuthFooterLink(
            prompt: 'Sudah punya akun?',
            actionLabel: 'Masuk',
            onTap: () => AppRoutes.open(AppRoutes.login),
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: AppText.displayLgMobile(AppColors.onSurface),
                  children: [
                    const TextSpan(text: 'Atur semua '),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: AppColors.brandLime,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.bolt,
                            size: 18, color: AppColors.brandCharcoal),
                      ),
                    ),
                    const TextSpan(text: ' tagihan rutin tanpa lupa'),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.brandLavender,
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              child: const Icon(Icons.event_available_outlined,
                  size: 28, color: AppColors.brandCharcoal),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.md),
        Text(
          'Catat listrik, WiFi, hingga langganan bulanan dalam satu tempat '
          'dengan pengingat otomatis sebelum jatuh tempo.',
          style: AppText.bodyMd(AppColors.onSurfaceVariant),
        ),
      ],
    );
  }

  /// Dua kartu pratinjau. Angkanya statis (materi pemasaran), bukan data.
  Widget _buildPreviewCards() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(AppSpace.lg),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppColors.brandCobalt,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpace.xs),
                      Text('Terbayar',
                          style: AppText.labelMd(AppColors.onSurfaceVariant)),
                    ],
                  ),
                  const SizedBox(height: AppSpace.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('67%',
                          style: AppText.displayLgMobile(AppColors.onSurface)),
                      Text('8 dari 12 tagihan lunas',
                          style: AppText.bodySm(AppColors.onSurfaceVariant)),
                    ],
                  ),
                  const SizedBox(height: AppSpace.md),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.md,
                      vertical: AppSpace.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brandLime,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text('Tepat waktu',
                        style: AppText.labelMd(AppColors.brandCharcoal)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(AppSpace.lg),
              decoration: BoxDecoration(
                color: AppColors.brandLavender,
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('H-3',
                          style: AppText.headlineLg(AppColors.brandCharcoal,
                              tabular: true)),
                      Text('Pengingat otomatis sebelum jatuh tempo',
                          style: AppText.bodySm(AppColors.brandCharcoal)),
                    ],
                  ),
                  const SizedBox(height: AppSpace.md),
                  SizedBox(
                    height: 48,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _bar(20, AppColors.surfaceContainerLowest),
                        const SizedBox(width: AppSpace.xs),
                        _bar(32, AppColors.brandCobalt),
                        const SizedBox(width: AppSpace.xs),
                        _bar(48, AppColors.brandCharcoal),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(double height, Color color) => Expanded(
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
      );

  Widget _buildStepDots() {
    Widget dot(double width, Color color) => Container(
          width: width,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
          ),
        );
    return Semantics(
      label: 'Langkah 1 dari 1',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          dot(24, AppColors.brandCharcoal),
          const SizedBox(width: AppSpace.xs),
          dot(8, AppColors.outlineVariant),
          const SizedBox(width: AppSpace.xs),
          dot(8, AppColors.outlineVariant),
        ],
      ),
    );
  }
}
