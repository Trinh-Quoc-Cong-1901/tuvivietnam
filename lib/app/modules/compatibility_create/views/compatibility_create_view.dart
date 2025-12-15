import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/compatibility_create_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/pattern_background.dart';
import '../../../core/widgets/positioned_user_avatar.dart';
import '../../../core/widgets/profile_details_fields.dart';
import '../../../core/widgets/custom_back_button.dart';

class CompatibilityCreateView extends GetView<CompatibilityCreateController> {
  const CompatibilityCreateView({super.key});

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
                  children: [
                    _buildHeader(),
                    SizedBox(height: 6.h),
                    _buildFormCard(),
                  ],
                ),
              ),
              PositionedUserAvatar(top: 210, left: 0, right: 0, avatarSize: 86),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(18.w, 12.h, 12.w, 28.h),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18.r),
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
          SizedBox(height: 35.h),
          Obx(
            () => ProfileDetailsFields(
              controller: controller,
              nameLabel: controller.isFinalStep
                  ? 'Tên của đối phương'
                  : 'Tên của tôi',
            ),
          ),
          SizedBox(height: 20.h),
          _buildActionButtons(),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Obx(() {
        if (controller.isFinalStep) {
          return Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: controller.backStep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.greyLight,
                    foregroundColor: Colors.black87,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  child: Text(
                    'Quay lại',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: ElevatedButton(
                  onPressed: controller.canCreate.value
                      ? controller.createCompatibility
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: controller.canCreate.value
                        ? AppColors.primary
                        : AppColors.greyLight,
                    foregroundColor: Colors.white,
                    elevation: controller.canCreate.value ? 4 : 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  child: Text(
                    'Tạo bộ lá số',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          );
        }
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: controller.canNext.value ? controller.nextStep : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: controller.canNext.value
                  ? AppColors.primary
                  : AppColors.greyLight,
              foregroundColor: Colors.white,
              elevation: controller.canNext.value ? 4 : 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
            ),
            child: Text(
              'Tiếp theo',
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
            ),
          ),
        );
      }),
    );
  }
}
