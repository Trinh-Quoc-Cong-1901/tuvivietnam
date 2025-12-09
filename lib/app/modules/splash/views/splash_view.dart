import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    print('🏗️ SplashView build() called - using GetView<SplashController>');
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.splashGradient,
        ),
        child: Stack(
          children: [
            // Decorative pattern at top
            Positioned(
              top: -550.h,
              left: 0,
              right: 0,
              child: Image.asset(
                'assets/images/pattern.png',
                width: double.infinity,
                height: 800.h,
                fit: BoxFit.cover,
                opacity: const AlwaysStoppedAnimation(0.3),
                errorBuilder: (context, error, stackTrace) {
                  print('❌ Pattern image (top) failed to load: $error');
                  return Container(
                    width: double.infinity,
                    height: 800.h,
                    color: Colors.white.withOpacity(0.1),
                  );
                },
              ),
            ),
            // Decorative pattern at bottom
            Positioned(
              bottom: -550.h,
              left: 0,
              right: 0,
              child: Transform.scale(
                scaleY: -1, // Flip vertically
                child: Image.asset(
                  'assets/images/pattern.png',
                  width: double.infinity,
                  height: 800.h,
                  fit: BoxFit.cover,
                  opacity: const AlwaysStoppedAnimation(0.3),
                  errorBuilder: (context, error, stackTrace) {
                    print('❌ Pattern image (bottom) failed to load: $error');
                    return Container(
                      width: double.infinity,
                      height: 800.h,
                      color: Colors.white.withOpacity(0.1),
                    );
                  },
                ),
              ),
            ),
            // Main content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Splash Icon
                  ClipOval(
                    child: Image.asset(
                      'assets/icons/logo.png',
                      width: 80.w,
                      height: 80.w,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.filter_vintage_outlined,
                          size: 80.sp,
                          color: AppColors.white,
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 12.h),
                  // App Title
                  Text(
                    'Xem Tử Vi',
                    style: TextStyle(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}