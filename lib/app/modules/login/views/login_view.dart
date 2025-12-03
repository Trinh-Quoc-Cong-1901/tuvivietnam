import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controllers/login_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../widgets/social_login_button.dart';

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
                                            style: TextStyle(color: Color(0xFF3538CD)),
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
                                    Obx(
                                      () => Text(
                                        controller.isSignUpMode.value
                                            ? 'Chọn phương thức đăng ký'
                                            : 'Chọn phương thức đăng nhập',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 16.sp,
                                          color: AppColors.onboardingDescription,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),

                                    SizedBox(height: 12.h),

                                    // Google Sign In Button
                                    Obx(
                                      () => SocialLoginButton(
                                        socialType: SocialLoginType.google,
                                        actionType: controller.isSignUpMode.value
                                            ? ActionType.signUp
                                            : ActionType.signIn,
                                        onPressed: controller.signInWithGoogle,
                                        isLoading: controller.isGoogleLoading.value,
                                      ),
                                    ),

                                    SizedBox(height: 12.h),

                                    // Apple Sign In Button
                                    Obx(
                                      () => SocialLoginButton(
                                        socialType: SocialLoginType.apple,
                                        actionType: controller.isSignUpMode.value
                                            ? ActionType.signUp
                                            : ActionType.signIn,
                                        onPressed: controller.signInWithApple,
                                        isLoading: controller.isAppleLoading.value,
                                      ),
                                    ),

                                    SizedBox(height: 12.h),

                                    // Zalo Sign In Button
                                    Obx(
                                      () => SocialLoginButton(
                                        socialType: SocialLoginType.zalo,
                                        actionType: controller.isSignUpMode.value
                                            ? ActionType.signUp
                                            : ActionType.signIn,
                                        onPressed: controller.signInWithZalo,
                                        isLoading: controller.isZaloLoading.value,
                                      ),
                                    ),
                                    SizedBox(height: 24.h),
                                    // Login link
                                    Obx(
                                      () => Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            controller.isSignUpMode.value
                                                ? 'Bạn đã có tài khoản? '
                                                : 'Bạn chưa có tài khoản? ',
                                            style: TextStyle(
                                              fontSize: 16.sp,
                                              color: AppColors.onboardingDescription,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: controller.toggleMode,
                                            child: Text(
                                              controller.isSignUpMode.value
                                                  ? 'Đăng nhập ngay'
                                                  : 'Đăng ký ngay',
                                              style: TextStyle(
                                                fontSize: 16.sp,
                                                color: Color(0xFF444CE7),
                                                fontWeight: FontWeight.w600,
                                                decorationColor: AppColors.primary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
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
                                          fontWeight: FontWeight.w500,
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