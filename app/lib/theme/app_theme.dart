import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colour tokens copied from the CampusMart HTML prototype.
class AppColors {
  static const ink = Color(0xFF17221E);
  static const muted = Color(0xFF7B8580);
  static const line = Color(0xFFE9EEEB);
  static const bg = Color(0xFFEAF2F7);
  static const green = Color(0xFF146B50);
  static const mint = Color(0xFFE8F5EF);
  static const headerGreen = Color(0xFF08AD48);
  static const priceGreen = Color(0xFF08A84B);
  static const danger = Color(0xFFC24D42);
  static const dangerBg = Color(0xFFFFF0EE);
  static const heartOn = Color(0xFFE65E67);
  static const heartOff = Color(0xFF64716A);
  static const navInactive = Color(0xFF929B96);
  static const fieldBorder = Color(0xFFE1E8E3);
  static const fieldFocus = Color(0xFF69A98D);
  static const chipBg = Color(0xFFEDF2F4);
  static const chipText = Color(0xFF53646C);
  static const metaText = Color(0xFF81939B);
  static const headerHint = Color(0xFF77858B);
  static const imageBg = Color(0xFFDFE8EC);
  static const detailImageBg = Color(0xFFEDF1EE);
  static const tagBg = Color(0xFFEDF7F1);
  static const tagText = Color(0xFF267454);
  static const pillBg = Color(0xFFF1F4F2);
  static const pillText = Color(0xFF69766F);
  static const pillGreenBg = Color(0xFFE6F5ED);
  static const pillGreenText = Color(0xFF24714F);
  static const pillOrangeBg = Color(0xFFFFF2E4);
  static const pillOrangeText = Color(0xFFB66A21);
  static const avatarBg = Color(0xFFD9EEE3);
  static const catEmojiBg = Color(0xFFF0F6F2);
  static const outlineBorder = Color(0xFFCFE2D8);
}

/// Text styles: DM Sans for body text, Manrope for headings (as in the prototype).
class AppText {
  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.dmSans(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextStyle head({
    double size = 18,
    FontWeight weight = FontWeight.w800,
    Color color = AppColors.ink,
    double letterSpacing = -0.45,
    double? height,
  }) =>
      GoogleFonts.manrope(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );
}

/// 1850000 -> "UGX 1,850,000".
String formatMoney(num value, {String prefix = 'UGX'}) {
  final digits = value.round().abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(',');
    buf.write(digits[i]);
  }
  final sign = value < 0 ? '-' : '';
  return '$prefix $sign$buf';
}

InputDecoration fieldDecoration({String? hint}) {
  OutlineInputBorder border(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c, width: 1),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: AppText.body(size: 13, color: const Color(0xFF9AA39E)),
    filled: true,
    fillColor: Colors.white,
    isDense: true,
    contentPadding: const EdgeInsets.all(12),
    border: border(AppColors.fieldBorder),
    enabledBorder: border(AppColors.fieldBorder),
    focusedBorder: border(AppColors.fieldFocus),
    errorBorder: border(AppColors.danger),
    focusedErrorBorder: border(AppColors.danger),
    errorStyle: AppText.body(size: 11, color: AppColors.danger),
  );
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.green,
      primary: AppColors.green,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: AppColors.bg,
  );
  return base.copyWith(
    textTheme: GoogleFonts.dmSansTextTheme(base.textTheme)
        .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
  );
}
