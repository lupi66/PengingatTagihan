import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../controllers/profile_controller.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_header.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/divided_card.dart';
import '../widgets/info_row.dart';
import '../widgets/initials_avatar.dart';
import '../widgets/pill_button.dart';
import '../widgets/settings_switch_tile.dart';

class ProfilPage extends GetView<ProfileController> {
  const ProfilPage({super.key});

  Future<void> _logout(BuildContext context) async {
    final ok = await showConfirmDialog(
      context: context,
      icon: Icons.logout,
      iconBackground: AppColors.errorContainer,
      iconColor: AppColors.onErrorContainer,
      title: 'Keluar dari MoneyMate?',
      message: 'Untuk masuk kembali Anda memerlukan koneksi internet.',
      confirmLabel: 'Ya, keluar',
      confirmBackground: AppColors.error,
      confirmForeground: Colors.white,
    );
    if (!ok) return;
    await controller.logout();
    AppRoutes.offAll(AppRoutes.login);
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
            child: GetBuilder<ProfileController>(
              builder: (_) => SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: AppSpace.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppHeader(
                      subtitle: 'Akun & preferensi',
                      title: 'Profil akun',
                      // Sudah di halaman Profil: ketuk avatar tidak berbuat apa-apa.
                      onAvatarTap: () {},
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.pageMargin,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildIdentityCard(),
                          const SizedBox(height: AppSpace.md),
                          PillButton(
                            label: 'Edit akun',
                            icon: Icons.edit_outlined,
                            background: AppColors.brandCharcoal,
                            foreground: Colors.white,
                            onPressed: () =>
                                AppRoutes.open(AppRoutes.editProfile),
                          ),
                          const SizedBox(height: AppSpace.xl),
                          _buildReminderSettings(),
                          const SizedBox(height: AppSpace.xl),
                          _buildAccountInfo(),
                          const SizedBox(height: AppSpace.xl),
                          PillButton(
                            label: 'Keluar dari akun',
                            icon: Icons.logout,
                            background: AppColors.errorContainer,
                            foreground: AppColors.onErrorContainer,
                            onPressed: controller.loggingOut ? null : () => _logout(context),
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
      bottomNavigationBar: AppBottomNav(
        currentRoute: AppRoutes.profile,
        onActiveTap: () {},
      ),
    );
  }

  Widget _buildIdentityCard() {
    final p = controller.user;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: AppColors.brandLavender,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Row(
        children: [
          InitialsAvatar(initials: p.initials, size: 64),
          const SizedBox(width: AppSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(controller.displayName,
                    style: AppText.headlineMd(AppColors.brandCharcoal)),
                const SizedBox(height: AppSpace.xs),
                Text(p.email, style: AppText.bodyMd(AppColors.brandCharcoal)),
                const SizedBox(height: AppSpace.xs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.md,
                    vertical: AppSpace.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brandLime,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(controller.activeBillsLabel,
                      style: AppText.labelMd(AppColors.brandCharcoal)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pengaturan pengingat',
            style: AppText.headlineSm(AppColors.onSurface)),
        const SizedBox(height: AppSpace.md),
        DividedCard(
          children: [
            SettingsSwitchTile(
              icon: Icons.notifications_active_outlined,
              title: 'Pengingat otomatis H-3',
              subtitle: 'Kirim notifikasi 3 hari sebelum jatuh tempo',
              value: controller.autoReminder,
              onChanged: controller.setAutoReminder,
            ),
            SettingsSwitchTile(
              icon: Icons.schedule,
              title: 'Ringkasan pagi (09:00)',
              subtitle: 'Pengingat harian untuk tagihan belum lunas',
              value: controller.morningSummary,
              onChanged: controller.setMorningSummary,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAccountInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Informasi akun', style: AppText.headlineSm(AppColors.onSurface)),
        const SizedBox(height: AppSpace.md),
        DividedCard(
          children: [
            const InfoRow(label: 'Mata uang', value: 'IDR (Rupiah)'),
            InfoRow(
              label: 'ID Pengguna',
              value: controller.shortUserId,
              valueStyle: AppText.monoMd(AppColors.onSurface),
            ),
            InfoRow(
              label: 'Versi aplikasi',
              value: ProfileController.appVersion,
              valueStyle: AppText.labelMd(AppColors.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }
}
