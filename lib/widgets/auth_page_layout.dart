import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_dimens.dart';

/// Kerangka halaman Auth/Onboarding: [header] di atas, [body] di tengah,
/// [footer] di bawah (justify-between), bisa di-scroll di layar kecil.
class AuthPageLayout extends StatelessWidget {
  const AuthPageLayout({
    super.key,
    required this.header,
    required this.body,
    required this.footer,
    this.bodyVerticalPadding = AppSpace.xl,
  });

  final Widget header;
  final Widget body;
  final Widget footer;
  final double bodyVerticalPadding;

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
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        header,
                        Padding(
                          padding: EdgeInsets.symmetric(
                              vertical: bodyVerticalPadding),
                          child: body,
                        ),
                        footer,
                      ],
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
}
