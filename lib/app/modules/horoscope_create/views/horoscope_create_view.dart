import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/horoscope_create_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/pattern_background.dart';
import '../../../core/widgets/positioned_user_avatar.dart';
import '../../../core/widgets/profile_details_fields.dart';
import '../../../core/widgets/custom_back_button.dart';

class HoroscopeCreateView extends GetView<HoroscopeCreateController> {
  const HoroscopeCreateView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: RefreshIndicator(
        onRefresh: () async {},
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Stack(
            children: [
              PatternBackground.eventCountdown(),
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [_buildHeader(context), _buildFormCard()],
                ),
              ),
              // Positioned avatar
              PositionedUserAvatar(
                top: Navigator.canPop(context)
                    ? 210 // With back button
                    : 170, // Without back button (adjust for shorter header)
                left: 0,
                right: 0,
                avatarSize: 86,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(18.w, 12.h, 12.w, 28.h),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Only show back button if there's a screen to go back to
          if (Navigator.canPop(context))
            TransparentBackButton(onTap: Get.back),
          SizedBox(height: 6.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 0.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tạo lá số tử vi',
                  style: TextStyle(
                    fontSize: 24.sp,
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Nhập thông tin ngày sinh và họ tên\nđể tạo lá số tử vi của bạn',
                  style: TextStyle(
                    fontSize: 18.sp,
                    color: Colors.white.withValues(alpha: 0.9),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 25.h),
          // Avatar is now positioned using PositionedUserAvatar in Stack
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(18.r),
          topRight: Radius.circular(18.r),
          bottomLeft: Radius.zero,
          bottomRight: Radius.zero,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),

      child: Column(
        children: [
          SizedBox(height: 36.h),
          // Use ProfileDetailsFields for all form fields
          ProfileDetailsFields(controller: controller),
          // Submit button
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 24.h),
            child: GetBuilder<HoroscopeCreateController>(
              builder: (_) => ElevatedButton(
                onPressed: controller.isFormValid
                    ? controller.createSheet
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: controller.isFormValid
                      ? AppColors.primary
                      : AppColors.greyLight,
                  foregroundColor: controller.isFormValid
                      ? AppColors.white
                      : AppColors.textSecondary,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  elevation: controller.isFormValid ? 3 : 0,
                ),
                child: Text(
                  'Tạo Lá Số',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
