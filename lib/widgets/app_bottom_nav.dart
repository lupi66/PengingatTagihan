import 'package:flutter/material.dart';

import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';

class _NavItem {
  const _NavItem(this.route, this.label, this.icon, this.activeIcon);

  final String route;
  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Bottom navigation bersama. [currentRoute] menentukan tab aktif.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentRoute,
    this.onActiveTap,
  });

  final String currentRoute;

  /// Dipanggil saat tab yang sedang aktif diketuk (default: tidak ada aksi).
  /// Berguna di halaman dalam, mis. Riwayat → kembali ke Reports.
  final VoidCallback? onActiveTap;

  static const List<_NavItem> _items = [
    _NavItem(AppRoutes.home, 'Home', Icons.home_outlined, Icons.home),
    _NavItem(AppRoutes.bills, 'Bills', Icons.receipt_long_outlined,
        Icons.receipt_long),
    _NavItem(AppRoutes.reports, 'Reports', Icons.bar_chart_outlined,
        Icons.bar_chart),
    _NavItem(AppRoutes.profile, 'Profile', Icons.person_outline, Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerLowest,
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.lg,
                vertical: AppSpace.sm,
              ),
              decoration: const BoxDecoration(
                border:
                    Border(top: BorderSide(color: AppColors.outlineVariant)),
              ),
              child: Row(
                children: [
                  for (final item in _items)
                    _NavButton(
                      item: item,
                      active: item.route == currentRoute,
                      onTap: () => AppRoutes.switchTab(item.route),
                      onActiveTap: onActiveTap,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.active,
    required this.onTap,
    this.onActiveTap,
  });

  final _NavItem item;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback? onActiveTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: active ? onActiveTap : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.lg,
                  vertical: AppSpace.xs,
                ),
                decoration: BoxDecoration(
                  color: active ? AppColors.brandCharcoal : null,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Icon(
                  active ? item.activeIcon : item.icon,
                  size: 20,
                  color: active ? Colors.white : AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                item.label,
                style: AppText.labelMd(
                  active ? AppColors.onSurface : AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
