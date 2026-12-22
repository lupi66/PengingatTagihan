import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../services/auth_service.dart';
import 'initials_avatar.dart';

/// Header bersama: teks kiri, tombol notifikasi + avatar kanan.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.subtitle,
    required this.title,
    this.onAvatarTap,
  });

  final String subtitle;
  final String title;

  /// Default: buka Profil. Di halaman Profil sendiri isi dengan fungsi kosong.
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.pageMargin,
        AppSpace.xl,
        AppSpace.pageMargin,
        AppSpace.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subtitle,
                    style: AppText.labelMd(AppColors.onSurfaceVariant)),
                Text(title, style: AppText.headlineLg(AppColors.onSurface)),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.md),
          _NotificationButton(
            onTap: () => AppRoutes.open(AppRoutes.notifications),
          ),
          const SizedBox(width: AppSpace.sm),
          _Avatar(
            onTap: onAvatarTap ??
                () => AppRoutes.open(AppRoutes.profile),
          ),
        ],
      ),
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Notifikasi tagihan',
      button: true,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surfaceContainerLowest,
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: const Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.notifications_none,
                  size: 20, color: AppColors.onSurface),
              Positioned(
                top: 10,
                right: 10,
                child: SizedBox(
                  width: 8,
                  height: 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Buka profil',
      button: true,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Obx(() => InitialsAvatar(
              initials: Get.find<AuthService>().user.value?.initials ?? '?',
            )),
      ),
    );
  }
}
