import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../controllers/premium_controller.dart';
import '../../routes/app_pages.dart';
import '../utils/device_utils.dart';

/// Premium Card Widget with reactive status detection
/// - PremiumStatus.free: Navigate to premium upgrade
/// - PremiumStatus.limited: Navigate to premium upgrade
/// - PremiumStatus.unlimited: Navigate to horoscope create
class PremiumCardWidget extends StatelessWidget {
  final VoidCallback? onUpgradeTap; // Optional fallback callback

  const PremiumCardWidget({
    super.key,
    this.onUpgradeTap,
  });

  /// Get premium controller instance
  PremiumController get _premiumController {
    try {
      return PremiumController.instance;
    } catch (e) {
      // If controller not found, try to get it normally
      return Get.find<PremiumController>();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final currentStatus = _premiumController.premiumStatus;
      final remainingSheets = _premiumController.horoscopeSheetsCount;

      // Layout cho tài khoản miễn phí
      if (currentStatus == PremiumStatus.free) {
        return _buildFreeLayout();
      }

      // Layout cho tài khoản hữu hạn và vô hạn
      return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: currentStatus == PremiumStatus.unlimited
            ? [
                Color(0xFF65A0FD),
                Color(0xFF4CD8D0),
              ]
            : [
                Color(0xFF444CE7),
                Color(0xFF8098F9),
              ],
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: currentStatus == PremiumStatus.unlimited ? Color(0xFF8098F9) : Color(0xFF6172F3),
          width: 1.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background decorative image
          Positioned(
            right: -20.w,
            top: -20.h,
            child: Opacity(
              opacity: 0.3,
              child: Image.asset(
                'assets/images/pattern.png',
                width: 120.w,
                height: 120.w,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  print('❌ PremiumCard pattern image failed to load: $error');
                  return SizedBox(width: 120.w, height: 120.w);
                },
              ),
            ),
          ),
          // Background image behind "Mua Ngay" button
          Positioned(
            left: 0.w,
            bottom: -20.h,
            child: Opacity(
              opacity: 1,
              child: Image.asset(
                'assets/images/Success.png',
                width: 143.w,
                errorBuilder: (context, error, stackTrace) {
                  print('❌ PremiumCard Success image failed to load: $error');
                  return SizedBox(width: 143.w);
                },
              ),
            ),
          ),
          // "Vô hạn" text at top right
          if (currentStatus == PremiumStatus.unlimited)
            Positioned(
              top: 0.h,
              right: 0.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFF3538CD),
                      Color(0xFF6172F3),
                    ],
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(12.r),
                    topRight: Radius.circular(15.r),
                  ),
                ),
                child: Text(
                  'Vô hạn',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ),
          // Main content
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tài khoản Premium',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textOnPrimary,
                        ),
                      ),
                      Text(
                        currentStatus == PremiumStatus.unlimited
                          ? 'Tài khoản của bạn có quyền\ntạo lá số không giới hạn'
                          : 'Còn $remainingSheets lá số tử vi được xem\nchi tiết',
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: Colors.white,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      _buildButton(
                        text: currentStatus == PremiumStatus.unlimited ? 'Thêm Ngay Lá Số' : 'Mua Ngay',
                        onTap: () => _handleNavigation(currentStatus),
                      ),
                    ],
                  ),
                ),
                // Crown icon
                Image.asset(
                  currentStatus == PremiumStatus.unlimited ? 'assets/images/vohan.png' : 'assets/images/huuhan.png',
                  width: 98.w,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    }); // Close Obx
  }

  /// Build layout cho tài khoản miễn phí
  Widget _buildFreeLayout() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      height: DeviceUtils.isIPad ? 380.h : 120.h,
      clipBehavior: Clip.none,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/background_nangcap.jpg'),
          fit: BoxFit.cover,
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: Color.fromARGB(255, 255, 255, 255),
          width: 1.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15), // #000000 15%
            blurRadius: 14.r,                     // Blur: 14
            spreadRadius: 0,                      // Spread: 0
            offset: Offset(0, 2.h),              // X: 0, Y: 2
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Main content
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Column 1: Text content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Nâng cấp gói Premium',
                        style: TextStyle(
                          fontSize: DeviceUtils.isIPad ? 20.sp : 18.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: DeviceUtils.isIPad ? 6.h : 4.h),
                      Text(
                        'Phân tích chuyên sâu &\nxóa quảng cáo xem tử vi',
                        style: TextStyle(
                          fontSize: DeviceUtils.isIPad ? 18.sp : 16.sp,
                          color: Colors.white,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                // Column 2: Upgrade button
                _buildButton(
                  text: 'Nâng Cấp',
                  onTap: () => _handleNavigation(PremiumStatus.free),
                  verticalPadding: 4.h,
                  horizontalPadding: 12.w,
                  centerText: false,
                ),
              ],
            ),
          ),
          // Crown icon positioned image
          Positioned(
            top: -50.h,
            right: 0.w,
            child: Image.asset(
              'assets/images/vohan.png',
              width: 82.w,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Container(); // Hide if image not found
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Handle navigation based on premium status
  void _handleNavigation(PremiumStatus status) {
    print('🚀 PremiumCardWidget: Starting navigation for status: $status');

    try {
      switch (status) {
        case PremiumStatus.free:
          // Free status -> Navigate to premium upgrade
          print('🚀 PremiumCardWidget: Navigating to premium upgrade (free)');
          Get.toNamed(Routes.PREMIUM_UPGRADE, arguments: {
            'source': 'premium_card_free'
          });
          break;
        case PremiumStatus.limited:
          // Limited status -> Navigate to premium upgrade
          print('🚀 PremiumCardWidget: Navigating to premium upgrade (limited)');
          Get.toNamed(Routes.PREMIUM_UPGRADE, arguments: {
            'source': 'premium_card_limited'
          });
          break;
        case PremiumStatus.unlimited:
          // Unlimited status -> Navigate to horoscope create
          print('🚀 PremiumCardWidget: Navigating to horoscope create (unlimited)');
          Get.toNamed(Routes.HOROSCOPE_CREATE, arguments: {
            'source': 'premium_card_unlimited'
          });
          break;
      }
      print('✅ PremiumCardWidget: Navigation completed successfully');
    } catch (e) {
      print('❌ Navigation from PremiumCardWidget failed: $e');
      print('❌ Stack trace: ${StackTrace.current}');

      // Fallback to onUpgradeTap if available
      if (onUpgradeTap != null) {
        print('🔄 PremiumCardWidget: Using fallback onUpgradeTap callback');
        onUpgradeTap!();
      } else {
        print('⚠️ PremiumCardWidget: No fallback available');
      }
    }
  }

  /// Build button với style chung
  Widget _buildButton({
    required String text,
    required VoidCallback? onTap,
    double? verticalPadding,
    double? horizontalPadding,
    bool centerText = true,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding ?? 18.w, vertical: verticalPadding ?? 6.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFE3E3E3),
            ],
          ),
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: Colors.white,
            width: 2.w,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: centerText
          ? Center(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D31A6),
                ),
              ),
            )
          : Text(
              text,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D31A6),
              ),
            ),
      ),
    );
  }
}