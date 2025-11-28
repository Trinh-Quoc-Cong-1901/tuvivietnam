import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/utilities_controller.dart';
import '../../../core/constants/app_colors.dart';

/// Progress Section Widget
/// Widget hiển thị phần huy chương và progress tích lũy lá số
class ProgressSectionWidget extends StatelessWidget {
  final UtilitiesController controller;
  final Color? textColor;
  final Color? progressBackgroundColor;

  const ProgressSectionWidget({
    super.key,
    required this.controller,
    this.textColor,
    this.progressBackgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Row(
        children: [
          // Medal icon
          ClipOval(
            child: Image.asset(
              'assets/icons/huychuong.png',
              width: 32.w,
              height: 32.w,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 8.h,
                      width: 241.w,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        color: AppColors.white.withValues(alpha: 0.3),
                      ),
                      child: LinearProgressIndicator(
                        value: controller.attendanceProgress.value,
                        backgroundColor: progressBackgroundColor ?? AppColors.white,
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFAC414)),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    if (controller.attendanceCount.value > 0)
                      Positioned(
                        left: controller.attendanceCount.value >= controller.totalAttendanceTarget.value
                            ? (241.w - 24.w)
                            : (241.w * controller.attendanceProgress.value) - 13.w,
                        top: controller.attendanceCount.value >= controller.totalAttendanceTarget.value
                            ? -22.h
                            : -10.h,
                        child: Image.asset(
                          controller.attendanceCount.value >= controller.totalAttendanceTarget.value
                              ? 'assets/icons/chiakhoa.png'
                              : 'assets/icons/sao.png',
                          width: controller.attendanceCount.value >= controller.totalAttendanceTarget.value ? 48.w : 26.w,
                          height: controller.attendanceCount.value >= controller.totalAttendanceTarget.value ? 48.w : 26.w,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              controller.attendanceCount.value >= controller.totalAttendanceTarget.value
                                  ? Icons.vpn_key
                                  : Icons.star,
                              size: controller.attendanceCount.value >= controller.totalAttendanceTarget.value ? 48.w : 26.w,
                              color: Color(0xFFFAC414),
                            );
                          },
                        ),
                      ),
                  ],
                ),
                // Progress text
                Row(
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Tích lũy ',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: textColor ?? AppColors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: '${controller.attendanceCount.value}/${controller.totalAttendanceTarget.value}',
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: textColor ?? AppColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(
                            text: ' lá số',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: textColor ?? AppColors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}