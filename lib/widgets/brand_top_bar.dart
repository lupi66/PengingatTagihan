import 'package:flutter/material.dart';

import 'brand_mark.dart';

/// Bar atas: logo di kiri, [trailing] di kanan (mis. "Lewati", pill versi).
class BrandTopBar extends StatelessWidget {
  const BrandTopBar({super.key, required this.trailing});

  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [const BrandMark(), trailing],
    );
  }
}
