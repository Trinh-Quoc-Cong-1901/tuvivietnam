import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_colors.dart';
import '../../../routes/app_pages.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    print('🚀 SplashView initState() called');
    _navigateToNext();
  }

  void _navigateToNext() {
    Timer(const Duration(seconds: 2), () {
      print('🚪 Navigating to onboarding...');
      Get.offNamed(Routes.ONBOARDING);
    });
  }

  @override
  Widget build(BuildContext context) {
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
                      'assets/icons/splash.png',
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