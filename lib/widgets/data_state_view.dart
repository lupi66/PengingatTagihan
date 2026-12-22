import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../controllers/bill_repo_listener.dart';
import 'empty_state_card.dart';

/// Membungkus konten berbasis data tagihan dengan keadaan yang terlihat
/// oleh pengguna: memuat, gagal (dengan tombol coba lagi), dan offline.
class DataStateView extends StatelessWidget {
  const DataStateView({super.key, required this.state, required this.child});

  final BillRepoListener state;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (state.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 64),
        child: Center(
          child: Column(
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: AppSpace.md),
              Text('Memuat data tagihan...'),
            ],
          ),
        ),
      );
    }
    if (state.hasError) {
      return EmptyStateCard(
        icon: Icons.cloud_off_outlined,
        title: 'Gagal memuat data',
        message: state.errorMessage,
        actionLabel: 'Coba lagi',
        onAction: state.retry,
      );
    }
    if (!state.isOffline) return child;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OfflineBanner(onRetry: state.retry),
        const SizedBox(height: AppSpace.md),
        child,
      ],
    );
  }
}

/// Pita kecil saat aplikasi memakai data tersimpan di perangkat.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg, vertical: AppSpace.md),
      decoration: BoxDecoration(
        color: AppColors.warningContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off,
              size: 18, color: AppColors.onWarningContainer),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Text(
              'Offline: semua fitur tagihan tetap bisa dipakai. '
              'Perubahan tersimpan di HP dan dikirim saat online.',
              style: AppText.bodySm(AppColors.onWarningContainer),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Sinkronkan')),
        ],
      ),
    );
  }
}
