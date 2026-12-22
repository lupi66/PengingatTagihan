import 'package:flutter/material.dart';

import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';
import '../app/theme/app_text.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/brand_top_bar.dart';
import '../widgets/primary_pill_button.dart';

/// Perkenalan aplikasi: tiga slide yang bisa digeser.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const _slides = [_CatatSlide(), _PengingatSlide(), _LaporanSlide()];

  final PageController _pages = PageController();
  int _index = 0;

  bool get _isLast => _index == _slides.length - 1;

  void _goTo(int index) => _pages.animateToPage(
        index,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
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
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.xl),
              child: Column(
                children: [
                  _margin(
                    BrandTopBar(
                      trailing: GestureDetector(
                        onTap: () => AppRoutes.open(AppRoutes.login),
                        child: Text('Lewati',
                            style: AppText.labelMd(AppColors.primary)),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PageView(
                      controller: _pages,
                      onPageChanged: (i) => setState(() => _index = i),
                      children: [
                        for (final slide in _slides)
                          SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.pageMargin,
                              vertical: AppSpace.xl,
                            ),
                            child: slide,
                          ),
                      ],
                    ),
                  ),
                  _buildStepDots(),
                  const SizedBox(height: AppSpace.xl),
                  _margin(
                    PrimaryPillButton(
                      label: _isLast ? 'Mulai sekarang' : 'Lanjut',
                      onPressed: _isLast
                          ? () => AppRoutes.open(AppRoutes.register)
                          : () => _goTo(_index + 1),
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  AuthFooterLink(
                    prompt: 'Sudah punya akun?',
                    actionLabel: 'Masuk',
                    onTap: () => AppRoutes.open(AppRoutes.login),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _margin(Widget child) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.pageMargin),
        child: child,
      );

  Widget _buildStepDots() {
    return Semantics(
      label: 'Langkah ${_index + 1} dari ${_slides.length}',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < _slides.length; i++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _goTo(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.xs / 2, vertical: AppSpace.sm),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: i == _index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _index
                        ? AppColors.brandCharcoal
                        : AppColors.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Judul besar dengan ikon di tengah kalimat + penjelasan singkat.
class _SlideHero extends StatelessWidget {
  const _SlideHero({
    required this.before,
    required this.inlineIcon,
    required this.after,
    required this.sideIcon,
    required this.description,
  });

  final String before;
  final IconData inlineIcon;
  final String after;
  final IconData sideIcon;
  final String description;

  @override
  Widget build(BuildContext context) {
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
                    TextSpan(text: before),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: AppColors.brandLime,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(inlineIcon,
                            size: 18, color: AppColors.brandCharcoal),
                      ),
                    ),
                    TextSpan(text: after),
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
              child: Icon(sideIcon,
                  size: 28, color: AppColors.brandCharcoal),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.md),
        Text(
          description,
          style: AppText.bodyMd(AppColors.onSurfaceVariant),
        ),
      ],
    );
  }
}

BoxDecoration get _cardDecoration => BoxDecoration(
      color: AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      border: Border.all(color: AppColors.outlineVariant),
    );

/// Slide 1: mencatat semua tagihan.
class _CatatSlide extends StatelessWidget {
  const _CatatSlide();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SlideHero(
          before: 'Atur semua ',
          inlineIcon: Icons.bolt,
          after: ' tagihan rutin tanpa lupa',
          sideIcon: Icons.event_available_outlined,
          description:
              'Catat listrik, WiFi, hingga langganan bulanan dalam satu tempat '
              'dengan pengingat otomatis sebelum jatuh tempo.',
        ),
        const SizedBox(height: AppSpace.xl),
        _buildPreviewCards(),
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
}

/// Slide 2: pengingat jatuh tempo. Tagihan di kartu hanya contoh.
class _PengingatSlide extends StatelessWidget {
  const _PengingatSlide();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SlideHero(
          before: 'Diingatkan ',
          inlineIcon: Icons.notifications_active_outlined,
          after: ' sebelum jatuh tempo',
          sideIcon: Icons.alarm,
          description:
              'Notifikasi muncul di HP pukul 09:00, tiga hari sebelum dan '
              'tepat pada hari jatuh tempo. Jadi tidak ada lagi denda karena '
              'telat bayar.',
        ),
        const SizedBox(height: AppSpace.xl),
        _reminder(
          icon: Icons.wifi,
          title: 'WiFi rumah',
          subtitle: 'Jatuh tempo 3 hari lagi',
          badge: 'H-3',
          badgeColor: AppColors.brandLime,
        ),
        const SizedBox(height: AppSpace.md),
        _reminder(
          icon: Icons.bolt,
          title: 'Listrik',
          subtitle: 'Jatuh tempo hari ini',
          badge: 'Hari ini',
          badgeColor: AppColors.warningContainer,
        ),
        const SizedBox(height: AppSpace.md),
        Container(
          padding: const EdgeInsets.all(AppSpace.lg),
          decoration: BoxDecoration(
            color: AppColors.brandLavender,
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle_outline,
                  size: 24, color: AppColors.brandCharcoal),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Text(
                  'Sudah bayar? Tandai lunas dan pengingatnya berhenti.',
                  style: AppText.bodyMd(AppColors.brandCharcoal),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _reminder({
    required IconData icon,
    required String title,
    required String subtitle,
    required String badge,
    required Color badgeColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: _cardDecoration,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, size: 22, color: AppColors.brandCharcoal),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.titleMd(AppColors.onSurface)),
                Text(subtitle,
                    style: AppText.bodySm(AppColors.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: AppSpace.xs,
            ),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(badge, style: AppText.labelMd(AppColors.brandCharcoal)),
          ),
        ],
      ),
    );
  }
}

/// Slide 3: laporan bulanan dan pemakaian offline. Angkanya hanya contoh.
class _LaporanSlide extends StatelessWidget {
  const _LaporanSlide();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SlideHero(
          before: 'Pantau ',
          inlineIcon: Icons.bar_chart,
          after: ' pengeluaran tiap bulan',
          sideIcon: Icons.pie_chart_outline,
          description:
              'Lihat total tagihan, riwayat pembayaran, dan kategori yang '
              'paling banyak menghabiskan uang.',
        ),
        const SizedBox(height: AppSpace.xl),
        Container(
          padding: const EdgeInsets.all(AppSpace.lg),
          decoration: _cardDecoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pengeluaran per kategori',
                  style: AppText.titleMd(AppColors.onSurface)),
              const SizedBox(height: AppSpace.md),
              _category('Utilitas', 45, AppColors.brandCobalt),
              const SizedBox(height: AppSpace.md),
              _category('Internet', 30, AppColors.brandCharcoal),
              const SizedBox(height: AppSpace.md),
              _category('Langganan', 25, AppColors.brandLime),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.md),
        Container(
          padding: const EdgeInsets.all(AppSpace.lg),
          decoration: BoxDecoration(
            color: AppColors.brandLavender,
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          child: Row(
            children: [
              const Icon(Icons.wifi_off,
                  size: 24, color: AppColors.brandCharcoal),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tetap jalan tanpa internet',
                        style: AppText.titleMd(AppColors.brandCharcoal)),
                    Text(
                      'Internet hanya perlu saat daftar atau masuk. Data '
                      'tersimpan di HP dan dicadangkan saat online.',
                      style: AppText.bodySm(AppColors.brandCharcoal),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _category(String label, int percent, Color color) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppText.labelMd(AppColors.onSurface)),
            Text('$percent%',
                style: AppText.labelMd(AppColors.onSurfaceVariant)),
          ],
        ),
        const SizedBox(height: AppSpace.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: percent / 100,
            minHeight: 8,
            color: color,
            backgroundColor: AppColors.surfaceContainer,
          ),
        ),
      ],
    );
  }
}
