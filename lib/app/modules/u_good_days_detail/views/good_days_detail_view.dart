import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/pattern_background.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../controllers/good_days_detail_controller.dart';
import '../widgets/pinned_section_widget.dart';
import '../widgets/all_days_section_widget.dart';

/// View cho màn hình Good Days Detail
class GoodDaysDetailView extends GetView<GoodDaysDetailController> {
  const GoodDaysDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          PatternBackground.eventCountdown(),

          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(),
                SizedBox(height: 12.h),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(28),
                        topRight: Radius.circular(28),
                      ),
                    ),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeaderSection(),
                          SizedBox(height: 24.h),
                          _buildPinnedSection(),
                          SizedBox(height: 32.h),
                          _buildAllDaysSection(),
                          SizedBox(height: 20.h), // Extra padding at bottom
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build header
  Widget _buildHeader() {
    return Container(
      color: Colors.transparent,
      padding: EdgeInsets.only(left: 16.w, top: 8.h, bottom: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TransparentBackButton(onTap: () => Get.back()),

          Text(
            'Xem Ngày Tốt',
            style: TextStyle(
              fontSize: 22.sp,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),

          // Placeholder để center title
          SizedBox(width: 44.w),
        ],
      ),
    );
  }

  /// Build header section with description
  Widget _buildHeaderSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Xem ngày tốt được ghim',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'Có định nghĩa thường xem',
              style: TextStyle(
                fontSize: 16.sp,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: controller.onEditPinnedList,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 8.w,
              vertical: 6.h,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: Color(0xFF141414).withValues(alpha: 0.2),
                width: 1.w,
              ),
            ),
            child: Obx(() => Text(
              controller.isEditing ? 'Hoàn thành' : 'Chỉnh sửa',
              style: TextStyle(
                fontSize: 16.sp,
                color: Color(0xFF141414),
                fontWeight: FontWeight.w600, // Semibold
                height: 18.sp / 16.sp, // Line height 18px
              ),
            )),
          ),
        ),
      ],
    );
  }

  /// Build pinned section
  Widget _buildPinnedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() => Text(
          'Bạn đang ghim (${controller.pinnedCount})',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        )),
        SizedBox(height: 24.h),
        PinnedSectionWidget(controller: controller),
      ],
    );
  }

  /// Build all days section
  Widget _buildAllDaysSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tất cả xem ngày',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 24.h),
        AllDaysSectionWidget(controller: controller),
      ],
    );
  }
}
