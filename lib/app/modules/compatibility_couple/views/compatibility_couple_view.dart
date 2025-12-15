import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/pattern_background.dart';
import '../controllers/compatibility_couple_controller.dart';

class CompatibilityCoupleResultView
    extends GetView<CompatibilityCoupleController> {
  const CompatibilityCoupleResultView({super.key});

  final Color _heartColor = const Color(0xFFC11574);
  final Color _dividerColor = const Color(0x809CA3AF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          // 1. Background Layers
          PatternBackground.utilities(),
          PatternBackground.utilitiesCircle(),

          // 2. Main Content
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 24.h),
                        _buildHeader(),
                        SizedBox(height: 20.h),
                        _buildCoupleProfileCard(),
                        SizedBox(height: 80.h),
                      ],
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

  Widget _buildHeader() {
    return Text(
      'Tương hợp cặp đôi',
      style: TextStyle(
        fontSize: 24.sp,
        color: AppColors.white,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildCoupleProfileCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.primary, width: 2.w),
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
              Text(
                'Lá số cặp đôi',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Get.toNamed('/compatibility-create');
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.add,
                        size: 20.sp,
                        color: AppColors.primaryDark,
                      ),
                      Text(
                        ' Thêm',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.greyLight,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.white, width: 1.w),
            ),
            child: Column(
              children: [
                Obx(
                  () => _buildPersonContent(
                    controller.personOne.value,
                    isMe: true,
                  ),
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
                        child: Image.asset(
                          'assets/icons/traitim.png',
                          width: 30.sp,
                          height: 30.sp,
                          color: _heartColor,
                        ),
                      ),
                    ],
                  ),
                ),

                Obx(
                  () => _buildPersonContent(
                    controller.personTwo.value,
                    isMe: false,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonContent(CouplePerson person, {required bool isMe}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isMe ? 'Lá số của tôi' : 'Lá số đối phương',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.textBlue,
              ),
            ),
            _buildGenderTag(person.gender),
          ],
        ),
        SizedBox(height: 8.h),

        Text(
          person.name,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textBlack,
          ),
        ),
        SizedBox(height: 12.h),

        Text(
          'Cung mệnh: ${person.destiny}',
          style: TextStyle(fontSize: 16.sp, color: AppColors.textPrimary),
        ),
        SizedBox(height: 8.h),
        Text(
          'Cung thân: ${person.cungThan}',
          style: TextStyle(fontSize: 16.sp, color: AppColors.textPrimary),
        ),
        SizedBox(height: 12.h),

        Row(
          children: [
            Image.asset(
              'assets/icons/ngaysinh.png',
              width: 18.sp,
              height: 18.sp,
              color: AppColors.grey,
            ),
            SizedBox(width: 6.w),
            Text(
              '${person.birthDate}(${person.calendarType})',
              style: TextStyle(fontSize: 16.sp, color: AppColors.textPrimary),
            ),

            SizedBox(width: 12.w),

            Image.asset(
              'assets/icons/giosinh.png',
              width: 18.sp,
              height: 18.sp,
              color: AppColors.grey,
            ),
            SizedBox(width: 6.w),
            Text(
              person.timeRange,
              style: TextStyle(fontSize: 16.sp, color: AppColors.textPrimary),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGenderTag(CoupleGender gender) {
    final tagColor = controller.getGenderColor(gender);
    final bgColor = controller.getBackgroundColor(gender);
    final borderColor = controller.getBorderColor(gender);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.r,
            height: 6.r,
            decoration: BoxDecoration(color: tagColor, shape: BoxShape.circle),
          ),
          SizedBox(width: 4.w),

          Text(
            controller.getGenderLabel(gender),
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: tagColor,
            ),
          ),
        ],
      ),
    );
  }
}
