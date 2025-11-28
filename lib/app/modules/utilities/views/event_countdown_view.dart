import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controllers/event_countdown_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_back_button.dart';

/// Event Countdown View
/// Màn hình đếm ngược sự kiện
class EventCountdownView extends GetView<EventCountdownController> {
  const EventCountdownView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          // Pattern positioned at top-left
          Positioned(
            top: -562.w,
            left: 58.w,
            child: Opacity(
              opacity: 1,
              child: Image.asset(
                'assets/images/pattern.png',
                width: 842.w,
                height: 842.w,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return SizedBox(width: 200.w, height: 200.w);
                },
              ),
            ),
          ),
          // Main content
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: Center(
                    child: _buildContent(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build header with back button and title
  /// Tạo header với nút back và tiêu đề
  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        children: [
          // Back button
          TransparentBackButton(onTap: controller.goBack),
          // Title
          Expanded(
            child: Text(
              'Đếm Ngược Sự Kiện',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          // Empty space to balance back button
          SizedBox(width: 40.w),
        ],
      ),
    );
  }

  /// Build main content
  /// Tạo nội dung chính
  Widget _buildContent() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      constraints: BoxConstraints(
        maxWidth: double.infinity,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(28.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCircleWithIcon(),
            SizedBox(height: 20.h),
            _buildCountdown(),
            SizedBox(height: 30.h),
            _buildEventInfo(),
          ],
        ),
      ),
    );
  }

  /// Build countdown image
  /// Tạo hình ảnh countdown
  Widget _buildCircleWithIcon() {
    return Image.asset(
      'assets/images/coutdown.png',
      width: 200.w,
      height: 200.w,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: 200.w,
          height: 200.w,
          decoration: BoxDecoration(
            color: Color(0xFF8B5CF6).withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: Color(0xFF8B5CF6).withValues(alpha: 0.3),
              width: 2.w,
            ),
          ),
          child: Icon(
            Icons.schedule,
            color: Color(0xFF8B5CF6),
            size: 60.sp,
          ),
        );
      },
    );
  }

  /// Build countdown display
  /// Tạo hiển thị đếm ngược
  Widget _buildCountdown() {
    return Obx(() => Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Color(0xFFF5F8FF),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: Color(0xFF444CE7),
          width: 1.w,
        ),
      ),
      child: Column(
        children: [
          // Main countdown number
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${controller.days.value}',
                style: TextStyle(
                  fontSize: 38.sp,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F235B),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                'Ngày',
                style: TextStyle(
                  fontSize: 25.sp,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1F235B),
                ),
              ),
            ],
          ),
          // Hours, minutes, seconds
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildTimeUnit('${controller.hours.value}', 'giờ'),
              Text(' • ', style: TextStyle(color: Color(0xFFFAC414), fontSize: 32.sp)),
              _buildTimeUnit('${controller.minutes.value}', 'phút'),
              Text(' • ', style: TextStyle(color: Color(0xFFFAC414), fontSize: 32.sp)),
              _buildTimeUnit('${controller.seconds.value}', 'giây'),
            ],
          ),
        ],
        
      ),
    ));
  }

  /// Build time unit display
  /// Tạo hiển thị đơn vị thời gian
  Widget _buildTimeUnit(String value, String unit) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: value.padLeft(2, '0'),
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F235B),
            ),
          ),
          TextSpan(
            text: ' $unit',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1F235B),
            ),
          ),
        ],
      ),
    );
  }

  /// Build event information
  /// Tạo thông tin sự kiện
  Widget _buildEventInfo() {
    return Obx(() {
      if (controller.event.value == null) return SizedBox();

      return Column(
        children: [
          // Event title
          Text(
            controller.event.value!.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.3,
            ),
          ),
          SizedBox(height: 16.h),
          // Event date
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Color(0xFFF0F9FF),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: Color(0xFFB9E6FE),
                width: 1.w,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8.w,
                  height: 8.w,
                  decoration: BoxDecoration(
                    color: Color(0xFF026AA2),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  controller.formattedEventDate,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF026AA2),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          // Lunar date if available
          if (controller.lunarDateString.isNotEmpty)
            Text(
              controller.lunarDateString,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Color(0xFF036003),
              ),
            ),
        ],
      );
    });
  }
}

