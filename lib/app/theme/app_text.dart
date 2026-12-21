import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

/// Gaya teks MoneyMate. Mulish untuk display/headline/angka,
/// Instrument Sans untuk title/body/label.
class AppText {
  AppText._();

  static TextStyle displayLgMobile(Color c) => GoogleFonts.mulish(
        fontSize: 28,
        height: 34 / 28,
        letterSpacing: -0.5,
        fontWeight: FontWeight.w800,
        color: c,
        fontFeatures: _tabular,
      );

  static TextStyle headlineLg(Color c, {bool tabular = false}) =>
      GoogleFonts.mulish(
        fontSize: 24,
        height: 30 / 24,
        letterSpacing: -0.4,
        fontWeight: FontWeight.w700,
        color: c,
        fontFeatures: tabular ? _tabular : null,
      );

  static TextStyle headlineSm(Color c) => GoogleFonts.mulish(
        fontSize: 18,
        height: 24 / 18,
        letterSpacing: -0.15,
        fontWeight: FontWeight.w700,
        color: c,
      );

  /// Angka rupiah (font-headline + title-md di desain HTML).
  static TextStyle titleMdNumber(Color c) => GoogleFonts.mulish(
        fontSize: 16,
        height: 22 / 16,
        fontWeight: FontWeight.w600,
        color: c,
        fontFeatures: _tabular,
      );

  static TextStyle titleMd(Color c) => GoogleFonts.instrumentSans(
        fontSize: 16,
        height: 22 / 16,
        fontWeight: FontWeight.w600,
        color: c,
      );

  static TextStyle bodySm(Color c) => GoogleFonts.instrumentSans(
        fontSize: 12,
        height: 18 / 12,
        letterSpacing: 0.1,
        fontWeight: FontWeight.w400,
        color: c,
        fontFeatures: _tabular,
      );

  static TextStyle headlineMd(Color c) => GoogleFonts.mulish(
        fontSize: 20,
        height: 26 / 20,
        letterSpacing: -0.25,
        fontWeight: FontWeight.w700,
        color: c,
      );

  static TextStyle bodyMd(Color c) => GoogleFonts.instrumentSans(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
        color: c,
      );

  /// Source Code Pro 13px (mis. ID pengguna).
  static TextStyle monoMd(Color c) => GoogleFonts.sourceCodePro(
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w500,
        color: c,
      );

  static TextStyle labelMd(Color c) => GoogleFonts.instrumentSans(
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.1,
        fontWeight: FontWeight.w600,
        color: c,
        fontFeatures: _tabular,
      );

  static TextStyle labelLg(Color c) => GoogleFonts.instrumentSans(
        fontSize: 14,
        height: 18 / 14,
        fontWeight: FontWeight.w600,
        color: c,
      );
}
