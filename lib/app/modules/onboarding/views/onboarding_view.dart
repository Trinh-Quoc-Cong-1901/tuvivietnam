import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controllers/onboarding_controller.dart';
import 'onboarding_page_widget.dart';
import '../../../core/constants/app_colors.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header with skip button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 12.h),
              child: Row(
                children: [
                  TextButton(
                    onPressed: controller.navigateToMainScreen,
                    child: Text(
                      'Bỏ qua',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
            // PageView content
            Expanded(
              child: PageView.builder(
                controller: controller.pageController,
                itemCount: controller.pages.length,
                onPageChanged: controller.onPageChanged,
                itemBuilder: (context, index) {
                  final page = controller.pages[index];
                  return OnboardingPageWidget(
                    imageAsset: page.imageAsset,
                    title: page.title,
                    description: page.description,
                    isLastPage: index == controller.pages.length - 1,
                    onButtonPressed: controller.onNextPressed,
                  );
                },
              ),
            ),
            // Bottom section with indicator and next button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 16.h),
              child: Obx(
                () => SizedBox(
                  height: 48.h,
                  child: Stack(
                    children: [
                      // Page indicator (absolutely centered)
                      Align(
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(
                            controller.pages.length,
                            (index) => AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              margin: EdgeInsets.symmetric(horizontal: 4.w),
                              width: controller.currentIndex.value == index ? 32.w : 8.w,
                              height: 8.h,
                              decoration: BoxDecoration(
                                color: controller.currentIndex.value == index
                                    ? AppColors.primary
                                    : AppColors.indicatorInactive,
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Next button (aligned right)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: controller.onNextPressed,
                          child: Text(
                            'Tiếp theo',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}