import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../controllers/notifikasi_controller.dart';
import '../widgets/back_header.dart';
import '../widgets/data_state_view.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/notification_tile.dart';

class NotifikasiPage extends GetView<NotifikasiController> {
  const NotifikasiPage({super.key});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: GetBuilder<NotifikasiController>(
              builder: (_) {
                final reminders = controller.reminders;
                return SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: AppSpace.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BackHeader(
                        subtitle: 'Pengingat jatuh tempo',
                        title: 'Notifikasi',
                        backLabel: 'Kembali ke beranda',
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.md,
                            vertical: AppSpace.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandLime,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text('${reminders.length} aktif',
                              style:
                                  AppText.labelMd(AppColors.brandCharcoal)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.pageMargin,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildBanner(),
                            const SizedBox(height: AppSpace.lg),
                            if (!controller.remindersOn) ...[
                              EmptyStateCard(
                                icon: Icons.notifications_paused_outlined,
                                title: 'Pengingat otomatis dimatikan',
                                message: 'Notifikasi tidak dikirim. Aktifkan '
                                    'kembali di halaman Profil.',
                                actionLabel: 'Buka Profil',
                                onAction: () =>
                                    AppRoutes.switchTab(AppRoutes.profile),
                              ),
                              const SizedBox(height: AppSpace.lg),
                            ],
                            if (controller.isLoading || controller.hasError)
                              DataStateView(
                                  state: controller,
                                  child: const SizedBox.shrink())
                            else if (reminders.isEmpty)
                              const EmptyStateCard(
                                icon: Icons.notifications_off_outlined,
                                title: 'Tidak ada pengingat aktif',
                                message:
                                    'Tagihan yang belum dibayar dan memiliki '
                                    'pengingat akan muncul di sini.',
                              )
                            else
                              for (final bill in reminders) ...[
                                NotificationTile(
                                  bill: bill,
                                  onTap: () => AppRoutes.open(AppRoutes.billDetail,
                                    arguments: bill.id,
                                  ),
                                ),
                                const SizedBox(height: AppSpace.md),
                              ],
                          ],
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
    );
  }

  Widget _buildBanner() {
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.brandLavender,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.info_outline,
                size: 20, color: AppColors.brandCharcoal),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Text(
              'Pengingat dikirim pukul 09:00 pada H-3 dan hari jatuh tempo, '
              'hanya untuk tagihan yang belum dibayar dan pengingatnya aktif.',
              style: AppText.bodySm(AppColors.brandCharcoal),
            ),
          ),
        ],
      ),
    );
  }
}
