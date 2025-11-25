import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/app_colors.dart';

class OnboardingPageWidget extends StatelessWidget {
  final String imageAsset;
  final String title;
  final String description;
  final bool isLastPage;
  final VoidCallback? onButtonPressed;

  const OnboardingPageWidget({
    super.key,
    required this.imageAsset,
    required this.title,
    required this.description,
    this.isLastPage = false,
    this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.all(24.w),
      child: Column(
        children: [
              SizedBox(height: 60.h),
              // Image container
              Expanded(
                flex: 5,
                child: Center(
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: 300.w,
                      maxHeight: 300.h,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20.r),
                      child: Image.asset(
                        imageAsset,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: double.infinity,
                            height: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.greyLight,
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.image_outlined,
                                  size: 80.sp,
                                  color: AppColors.grey,
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  'Không thể tải ảnh',
                                  style: TextStyle(
                                    color: AppColors.grey,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 40.h),
              // Title and description
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onboardingTitle,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        description,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.onboardingDescription,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}