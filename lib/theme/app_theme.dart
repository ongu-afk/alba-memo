import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// 앱 전역 테마 정의.
///
/// - 제목 계열(headline/title): Gowun Batang (명조 느낌)
/// - 본문/입력 계열(body/label): Gowun Dodum (고운 돋움)
class AppTheme {
  AppTheme._();

  /// 제목용 폰트 (Gowun Batang).
  static TextStyle batang({
    double? fontSize,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.navy,
    double? height,
  }) {
    return GoogleFonts.gowunBatang(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  /// 본문용 폰트 (Gowun Dodum).
  static TextStyle dodum({
    double? fontSize,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.navy,
    double? height,
  }) {
    return GoogleFonts.gowunDodum(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  static ThemeData get light {
    final TextTheme base = ThemeData.light().textTheme;

    // 본문 기본 폰트는 Gowun Dodum, 제목 계열은 Gowun Batang으로 구성.
    final TextTheme textTheme = GoogleFonts.gowunDodumTextTheme(base).copyWith(
      displayLarge: GoogleFonts.gowunBatang(textStyle: base.displayLarge),
      displayMedium: GoogleFonts.gowunBatang(textStyle: base.displayMedium),
      displaySmall: GoogleFonts.gowunBatang(textStyle: base.displaySmall),
      headlineLarge: GoogleFonts.gowunBatang(textStyle: base.headlineLarge),
      headlineMedium: GoogleFonts.gowunBatang(textStyle: base.headlineMedium),
      headlineSmall: GoogleFonts.gowunBatang(textStyle: base.headlineSmall),
      titleLarge: GoogleFonts.gowunBatang(textStyle: base.titleLarge),
      titleMedium: GoogleFonts.gowunBatang(textStyle: base.titleMedium),
      titleSmall: GoogleFonts.gowunBatang(textStyle: base.titleSmall),
    ).apply(
      bodyColor: AppColors.navy,
      displayColor: AppColors.navy,
    );

    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.navy,
      primary: AppColors.navy,
      secondary: AppColors.pink,
      tertiary: AppColors.mint,
      surface: AppColors.surface,
      brightness: Brightness.light,
    ).copyWith(
      surface: AppColors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: colorScheme,
      textTheme: textTheme,
      fontFamily: GoogleFonts.gowunDodum().fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.navy,
        titleTextStyle: GoogleFonts.gowunBatang(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.navy,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.navy,
        foregroundColor: AppColors.background,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        hintStyle: GoogleFonts.gowunDodum(
          color: AppColors.navy.withValues(alpha: 0.5),
          fontSize: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: AppColors.navy, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: AppColors.navy, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: AppColors.navy, width: 2),
        ),
      ),
    );
  }
}
