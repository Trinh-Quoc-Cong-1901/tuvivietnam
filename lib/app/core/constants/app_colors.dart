import 'package:flutter/material.dart';

/// App color constants
/// Màu #6172F3 là màu chủ đạo của ứng dụng Xem Tử Vi
class AppColors {
  AppColors._();

  // Primary colors - Màu chính
  static const Color primary = Color(0xFF6172F3);
  static const Color primaryDark = Color(0xFF4F5BD6);
  static const Color primaryLight = Color(0xFF8B95F8);

  // Gradient colors - Màu gradient
  static const Color gradientStart = Color(0xFF6172F3);
  static const Color gradientEnd = Color(0xFF4F5BD6);

  // Secondary colors - Màu phụ
  static const Color secondary = Color(0xFFD4AF37);
  static const Color secondaryLight = Color(0xFFE8C547);
  static const Color secondaryDark = Color(0xFFB8941F);

  // Neutral colors - Màu trung tính
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey = Color(0xFF9CA3AF);
  static const Color greyLight = Color(0xFFF3F4F6);
  static const Color greyDark = Color(0xFF374151);
  static const Color indicatorInactive = Color(0xFFE0EAFF);

  // Onboarding specific colors - Màu riêng cho onboarding
  static const Color onboardingTitle = Color(0xFF2D3282);
  static const Color onboardingDescription = Color(0xFF262626);

  // Background colors - Màu nền
  static const Color background = Color(0xFFF8F9FF);
  static const Color backgroundDark = Color(0xFF0A1333);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1F2937);
  static const Color backgroundPink = Color(0xFFFDF2FA);
  static const Color backgroundGreen = Color(0XFFECFDF3);
  static const Color backgroundBlue = Color(0XFFEEF4FF);
  static const Color backgroundYellow = Color(0XFFFEFBE8);
  static const Color backgroundYellow300 = Color(0XFFFEEE94);

  // Status colors - Màu trạng thái
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Text colors - Màu chữ
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight = Color(0xFF9CA3AF);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textBlue = Color(0xFF444CE7);
  static const Color textBlack = Color(0xFF141414);
  static const Color textFemale = Color(0xFFBD16A7);
  static const Color textMale = Color(0XFF067647);
  static const Color textBrown = Color(0XFF542C0D);
  static const Color textNeutral = Color(0XFF595959);

  //Border colors - Màu viền
  static const Color borderFemale = Color(0xFFFCCEEE);
  static const Color borderMale = Color(0xFFABEFC6);
  static const Color borderOverview = Color(0XFFEAA907);

  // Splash screen colors - Màu màn hình splash
  static const Color splashBackground = primary;
  static const Color splashGradientStart = gradientStart;
  static const Color splashGradientEnd = gradientEnd;

  // Onboarding colors - Màu màn hình onboarding
  static const Color onboardingBackground = primary;
  static const Color onboardingGradientStart = gradientStart;
  static const Color onboardingGradientEnd = gradientEnd;
  static const Color onboardingCardBackground = white;
  static const Color onboardingText = white;
  static const Color onboardingButton = white;
  static const Color onboardingButtonText = primary;

  /// Common gradients used in the app
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [gradientStart, gradientEnd],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [splashGradientStart, splashGradientEnd],
  );

  static const LinearGradient onboardingGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [onboardingGradientStart, onboardingGradientEnd],
  );

  /// Helper methods for colors with opacity
  static Color primaryWithOpacity(double opacity) =>
      primary.withValues(alpha: opacity);
  static Color whiteWithOpacity(double opacity) =>
      white.withValues(alpha: opacity);
  static Color blackWithOpacity(double opacity) =>
      black.withValues(alpha: opacity);
}
