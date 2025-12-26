import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/pattern_background.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../controllers/compatibility_couple_controller.dart';
import '../widgets/couple_person_content.dart';

class CompatibilityCoupleResultView extends StatelessWidget {
  const CompatibilityCoupleResultView({super.key});

  final Color _heartColor = const Color(0xFFC11574);
  final Color _dividerColor = const Color(0x809CA3AF);

  @override
  Widget build(BuildContext context) {
    print('🏗️ CompatibilityCoupleResultView build() - checking controller...');

    final CompatibilityCoupleController controller =
        Get.isRegistered<CompatibilityCoupleController>()
            ? Get.find<CompatibilityCoupleController>()
            : Get.put(CompatibilityCoupleController());
    controller.syncRelationFromArgs();

    return Scaffold(
      body: Container(
        color: AppColors.primary,
        child: RefreshIndicator(
          onRefresh: controller.refreshData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Stack(
              children: [
                // Background layers
                PatternBackground.utilities(),
                PatternBackground.utilitiesCircle(),

                // Foreground content
                SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 16.h),
                      _buildHeader(context, controller),
                      SizedBox(height: 20.h),
                      _buildCoupleProfileCard(controller),
                      SizedBox(height: 80.h),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    CompatibilityCoupleController controller,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          TransparentBackButton(
            onTap: () => controller.smartBackNavigation(context),
          ),
          SizedBox(width: 12.w),
          Obx(
            () => Text(
              controller.headerTitle,
              style: TextStyle(
                fontSize: 24.sp,
                color: AppColors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoupleProfileCard(
    CompatibilityCoupleController controller,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Obx(
                () => Text(
                  controller.listTitle,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  final type = controller.relation.value ==
                          CompatibilityRelation.partner
                      ? 'partner'
                      : 'couple';
                  Get.toNamed('/compatibility-create', arguments: {'type': type});
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: Color(0xFFEEF4FF),
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.add,
                        size: 20.sp,
                        color: Color(0xFF2D31A6),
                      ),
                      Text(
                        'Thêm',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2D31A6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          // Display all couples in the list
          Obx(
            () => Column(
              children: controller.couplesList.isEmpty
                  ? [_buildEmptyState(controller)]
                  : controller.couplesList.asMap().entries.map((entry) {
                      final int index = entry.key;
                      final coupleData = entry.value;
                      return Column(
                        children: [
                          _buildSingleCoupleCard(
                            controller,
                            coupleData,
                            index,
                          ),
                          if (index < controller.couplesList.length - 1)
                            SizedBox(height: 18.h),
                        ],
                      );
                    }).toList(),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildSingleCoupleCard(
    CompatibilityCoupleController controller,
    CoupleData coupleData,
    int index,
  ) {
    return GestureDetector(
      onTap: () {
        final type = controller.relation.value == CompatibilityRelation.partner
            ? 'partner'
            : 'couple';
        Get.toNamed(
          '/compatibility-result',
          arguments: {'type': type, 'index': index},
        );
      },
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Color(0xFF8098F9), width: 1.w),
        ),
        child: Column(
          children: [
            CouplePersonContent(
              person: coupleData.personOne,
              isMe: true,
              controller: controller,
            ),

            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    height: 1.h,
                    color: _dividerColor,
                    margin: EdgeInsets.symmetric(horizontal: 0),
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    child: Obx(
                      () => Text(
                        controller.relation.value ==
                                CompatibilityRelation.partner
                            ? '💼'
                            : '💞',
                        style: TextStyle(
                          fontSize: 28.sp,
                          color: _heartColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            CouplePersonContent(
              person: coupleData.personTwo,
              isMe: false,
              controller: controller,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(CompatibilityCoupleController controller) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Color(0xFFE0E0E0), width: 1.w),
      ),
      child: Column(
        children: [
          Icon(
            Icons.favorite_border,
            size: 48.sp,
            color: Color(0xFFB0B0B0),
          ),
          SizedBox(height: 12.h),
          Obx(
            () => Text(
              controller.emptyTitle,
              style: TextStyle(
                fontSize: 16.sp,
                color: Color(0xFF666666),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Obx(
            () => Text(
              controller.emptySubtitle,
              style: TextStyle(
                fontSize: 14.sp,
                color: Color(0xFF999999),
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }


}
