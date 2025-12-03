import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../controllers/horoscope_result_controller.dart';

class HoroscopeResultView extends GetView<HoroscopeResultController> {
  const HoroscopeResultView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        leading: Padding(
          padding: EdgeInsets.only(left: 16.w, top: 8.h, bottom: 8.h),
          child: TransparentBackButton(
            onTap: Get.back,
          ),
        ),
      ),
      body: Stack(
        children: [
          // Background image positioned behind everything
          Positioned(
            top: -0.h,
            left: 0,
            right: 0,
            
            child: Image.asset(
              'assets/images/coutdown.png',
              width: 281.w,
            ),
            
          ),

          // Main content on top
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: Column(
                children: [
                  SizedBox(height: 50.h),

                  // Main card container with decorative curves
                  Stack(
                    children: [
                      // Main card
                      Container(
                        width: double.infinity,
                        margin: EdgeInsets.symmetric(horizontal: 0.w),
                        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 45.h),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Obx(() => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Avatar and name
                            Row(
                              children: [
                                Image.asset(
                                  'assets/icons/avatar.png',
                                  width: 42.sp,
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Text(
                                    controller.name.value,
                                    style: TextStyle(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF2D31A6),
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 20.h),

                            // Birth date with (DL) indicator
                            _buildInfoRow(
                              icon: Icons.calendar_today_outlined,
                              text: '${controller.formatDate(controller.birthDate.value)} (DL)',
                            ),

                            SizedBox(height: 12.h),

                            // Birth time
                            _buildInfoRow(
                              icon: Icons.access_time_outlined,
                              text: controller.birthHour.value,
                            ),

                            SizedBox(height: 12.h),

                            // Gender
                            _buildInfoRow(
                              icon: controller.getGenderIcon(controller.gender.value),
                              text: controller.gender.value,
                            ),

                            SizedBox(height: 40.h),

                            // Divider with dots
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                18,
                                (index) => Container(
                                  width: 6.w,
                                  height: 1.h,
                                  margin: EdgeInsets.only(right: 8.w),
                                  color: Color(0xFFC4C4C4),
                                ),
                              ),
                            ),

                            SizedBox(height: 30.h),

                            // Cung menh and cung than
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      Text(
                                        'Cung mệnh',
                                        style: TextStyle(
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF262626),
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        controller.cungMenh.value,
                                        style: TextStyle(
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF2D3282),
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                
                                Expanded(
                                  child: Column(
                                    children: [
                                      Text(
                                        'Cung thân',
                                        style: TextStyle(
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF262626),
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        controller.cungThan.value,
                                        style: TextStyle(
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF2D3282),
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                
                              ],
                            ),
                            
                          ],
                        )),
                      ),

                      // Left decorative curve
                      Positioned(
                        left: -16.w,
                        top: 240.h,
                        child: Container(
                          width: 30.w,
                          height: 30.h,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(30.r),
                              bottomRight: Radius.circular(30.r),
                            ),
                          ),
                        ),
                      ),

                      // Right decorative curve
                      Positioned(
                        right: -16.w,
                        top: 240.h,
                        child: Container(
                          width: 30.w,
                          height: 30.h,
                          decoration: BoxDecoration(
                           color: AppColors.primary,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(30.r),
                              bottomLeft: Radius.circular(30.r),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 30.h),

                  // View detail button
                  Container(
                    width: double.infinity,
                    height: 55.h,
                    margin: EdgeInsets.symmetric(horizontal: 0.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: controller.navigateToDetail,
                        borderRadius: BorderRadius.circular(24.r),
                        child: Center(
                          child: Text(
                            'Xem chi tiết lá số',
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D3282),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 80.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String text,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 23.sp,
          color: const Color(0xFF6172F3),
        ),
        SizedBox(width: 12.w),
        Text(
          text,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF2E2E2E),
          ),
        ),
      ],
    );
  }
}