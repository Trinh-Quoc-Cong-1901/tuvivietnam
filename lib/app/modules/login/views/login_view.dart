import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controllers/login_controller.dart';
import '../../../core/constants/app_colors.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          // Layer 1: Header image - Positioned ở top của toàn bộ màn hình
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 250.h,
            child: ClipRRect(
              child: Image.asset(
                'assets/images/login.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.landscape_outlined,
                          size: 120.sp,
                          color: AppColors.white.withValues(alpha: 0.8),
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'Xem Tử Vi',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 32.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),

          // Layer 2: Content section - Positioned có thể truy cập toàn bộ màn hình
          Positioned(
            top: 220.h, // Position content after header image (250h - 30h overlap)
            left: 0,
            right: 0,
            bottom: 0, // Extend to full screen bottom
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16.r),
                  topRight: Radius.circular(16.r),
                ),
              ),
              child: SafeArea(
                top: false, // Don't add safe area to top since image is already there
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: IntrinsicHeight(
                          child: Padding(
                            padding: EdgeInsets.all(24.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Main content
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    SizedBox(height: 12.h),

                                    // Main title
                                    RichText(
                                      textAlign: TextAlign.center,
                                      text: TextSpan(
                                        style: TextStyle(
                                          fontSize: 24.sp,
                                          fontWeight: FontWeight.bold,
                                          height: 1.3,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: 'Tham gia ngay ',
                                            style: TextStyle(color: AppColors.textPrimary),
                                          ),
                                          TextSpan(
                                            text: 'Xem Tử Vi',
                                            style: TextStyle(color: AppColors.primary),
                                          ),
                                          TextSpan(
                                            text: ' -',
                                            style: TextStyle(color: AppColors.textPrimary),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      'Nền tảng xem tử vi nhanh và chính xác',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 24.sp,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                        height: 1.3,
                                      ),
                                    ),

                                    SizedBox(height: 24.h),

                                    // Subtitle
                                    Text(
                                      'Chọn phương thức đăng ký',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        color: AppColors.onboardingDescription,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),

                                    SizedBox(height: 12.h),

                                    // Google Sign In Button
                                    Obx(
                                      () => SizedBox(
                                        height: 56.h,
                                        child: ElevatedButton.icon(
                                          onPressed: controller.isGoogleLoading.value
                                              ? null
                                              : controller.signInWithGoogle,
                                          icon: controller.isGoogleLoading.value
                                              ? SizedBox(
                                                  width: 20.w,
                                                  height: 20.w,
                                                  child: CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    valueColor: AlwaysStoppedAnimation<Color>(
                                                      AppColors.primary,
                                                    ),
                                                  ),
                                                )
                                              : Image.asset(
                                                  'assets/icons/google.png',
                                                  width: 24.w,
                                                  height: 24.w,
                                                  errorBuilder: (context, error, stackTrace) {
                                                    return Icon(
                                                      Icons.g_mobiledata,
                                                      size: 24.sp,
                                                      color: AppColors.error,
                                                    );
                                                  },
                                                ),
                                          label: Text(
                                            controller.isGoogleLoading.value
                                                ? 'Đang đăng ký...'
                                                : 'Đăng ký bằng Google',
                                            style: TextStyle(
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.white,
                                            foregroundColor: AppColors.primary,
                                            elevation: 0,
                                            side: BorderSide(
                                              color: Color(0xFF8C8C8C),
                                              width: 1.5,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(16.r),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    SizedBox(height: 12.h),

                                    // Apple Sign In Button
                                    Obx(
                                      () => SizedBox(
                                        height: 56.h,
                                        child: ElevatedButton.icon(
                                          onPressed: controller.isAppleLoading.value
                                              ? null
                                              : controller.signInWithApple,
                                          icon: controller.isAppleLoading.value
                                              ? SizedBox(
                                                  width: 20.w,
                                                  height: 20.w,
                                                  child: CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    valueColor: AlwaysStoppedAnimation<Color>(
                                                      AppColors.primary,
                                                    ),
                                                  ),
                                                )
                                              : Image.asset(
                                                  'assets/icons/apple.png',
                                                  width: 24.w,
                                                  height: 24.w,
                                                  errorBuilder: (context, error, stackTrace) {
                                                    return Icon(
                                                      Icons.apple,
                                                      size: 24.sp,
                                                      color: AppColors.primary,
                                                    );
                                                  },
                                                ),
                                          label: Text(
                                            controller.isAppleLoading.value
                                                ? 'Đang đăng ký...'
                                                : 'Đăng ký bằng Apple',
                                            style: TextStyle(
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.white,
                                            foregroundColor: AppColors.primary,
                                            elevation: 0,
                                            side: BorderSide(
                                              color: Color(0xFF8C8C8C),
                                              width: 1.5,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(16.r),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 24.h),
                                    // Login link
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Bạn đã có tài khoản? ',
                                          style: TextStyle(
                                            fontSize: 16.sp,
                                            color: AppColors.onboardingDescription,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: controller.navigateToLoginScreen,
                                          child: Text(
                                            'Đăng nhập ngay',
                                            style: TextStyle(
                                              fontSize: 16.sp,
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w600,
                                              decoration: TextDecoration.underline,
                                              decorationColor: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),

                                // Version info - sẽ được đẩy xuống cuối màn hình
                                Column(
                                  children: [
                                    Center(
                                      child: Text(
                                        'Phiên bản: 1.1.0',
                                        style: TextStyle(
                                          fontSize: 16.sp,
                                          color: Color(0xFF595959),
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          
        ],
      ),
    );
  }
}