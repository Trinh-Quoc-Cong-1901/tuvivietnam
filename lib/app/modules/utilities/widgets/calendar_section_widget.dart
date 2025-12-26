import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/utilities_controller.dart';
import '../../../core/constants/app_colors.dart';
import 'full_calendar_dialog.dart';
import '../../../routes/app_pages.dart';

/// Calendar Section Widget
/// Widget hiển thị phần lịch với banner điểm danh
class CalendarSectionWidget extends StatelessWidget {
  final UtilitiesController controller;

  const CalendarSectionWidget({
    super.key,
    required this.controller,
  });

  /// Handle button tap - either attendance or premium upgrade
  /// Xử lý tap button - hoặc điểm danh hoặc chuyển premium
  void _handleButtonTap() {
    final isAttendedToday = controller.isDateAttended(DateTime.now());

    if (isAttendedToday) {
      // Đã điểm danh, chuyển sang premium upgrade
      Get.toNamed(Routes.PREMIUM_UPGRADE);
    } else {
      // Chưa điểm danh, thực hiện điểm danh
      controller.markAttendanceForToday();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Main content column
        Column(
          children: [
            // Space for banner
            SizedBox(height: 5.h),
            // Calendar container
            Container(
              margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h), // Add bottom margin for shadow
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: Color(0xFFD9D9D9),
                  width: 1.w,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: Offset(0, 2),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Calendar content
                  Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      children: [
                        SizedBox(height: 6.h),
                        _buildCalendarHeader(),
                        SizedBox(height: 12.h),
                        _buildCalendarGrid(),
                        SizedBox(height: 16.h),
                        // Attendance button
                        SizedBox(
                          width: 255.w,
                          child: GestureDetector(
                            onTap: _handleButtonTap,
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 6.h),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [AppColors.primary, AppColors.primary],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  width: 2.w,
                                  color: Colors.white.withValues(alpha: 0.12),
                                ),
                                boxShadow: [
                                  // Drop shadow
                                  BoxShadow(
                                    color: Color(0x0D0A0D12), // #0A0D12 với 5% opacity
                                    offset: Offset(0, 1.h),
                                    blurRadius: 2.r,
                                    spreadRadius: 0,
                                  ),
                                ],
                              ),
                              child: Obx(() {
                                final isAttendedToday = controller.isDateAttended(DateTime.now());
                                return Text(
                                  isAttendedToday
                                      ? 'Đăng ký Premium nhận thêm'
                                      : 'Điểm danh nhận lá số',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.white,
                                  ),
                                );
                              }),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        // Background image - positioned at the back
        Positioned(
          top: 0.h,
          left: 16.w,
          right: 16.w,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Image.asset(
              'assets/images/diemdanh.png',
              height: 30.h,  
            ),
          ),
        ),
        // Text overlay - positioned at the back
        Positioned(
          top: -10.h,
          left: 16.w,
          right: 16.w,
          height: 50.h,
          child: Center(
            child: Text(
              "Điểm danh nhận lá số",
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
          ),
        ),
        // Icon at top right corner
        Positioned(
          top: 15.h,
          right: 25.w,
          child: GestureDetector(
            onTap: () {
              FullCalendarDialog.show(controller);
            },
            child: SizedBox(
              child: Image.asset(
                'assets/icons/zoom.png', // Icon zoom để mở calendar đầy đủ
                width: 20.w,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Build calendar header with navigation
  /// Tạo header lịch với navigation
  Widget _buildCalendarHeader() {
    return Obx(() {
      return Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Tháng năm ở bên trái
          Text(
            controller.formattedMonthYear,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(width: 3.w),
          // Mũi tên ở bên phải
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: controller.previousMonth,
                icon: Icon(
                  Icons.chevron_left,
                  color: AppColors.textPrimary,
                  size: 24.sp,
                ),
              ),
              IconButton(
                onPressed: controller.nextMonth,
                icon: Icon(
                  Icons.chevron_right,
                  color: AppColors.textPrimary,
                  size: 24.sp,
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  /// Build calendar grid
  /// Tạo lưới lịch (chỉ hiển thị tuần hiện tại)
  Widget _buildCalendarGrid() {
    const weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

    return Obx(() {
      final days = controller.daysInCurrentWeek; // Chỉ lấy tuần hiện tại

      return Row(
        children: List.generate(7, (dayIndex) {
          final date = days[dayIndex];
          final isToday = controller.isToday(date);
          final isAttended = controller.isDateAttended(date);
          final isSelected = controller.isDateSelected(date);
          final hasState = isToday || isAttended || isSelected;

          return Expanded(
            child: GestureDetector(
              onTap: () => controller.markAttendanceForDate(date),
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 2.w),
                padding: EdgeInsets.symmetric(vertical: 2.h),
                decoration: BoxDecoration(
                  color: hasState
                      ? _getDateBackgroundColor(isToday, isAttended, isSelected, true)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8.r),
                  border: (isToday || isSelected)
                      ? Border.all(color: Color(0xFF8098F9), width: 1.w)
                      : null,
                ),
                child: Column(
                  children: [
                    // Weekday header
                    Container(
                      height: 25.h,
                      alignment: Alignment.center,
                      child: Text(
                        weekdays[dayIndex],
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: isAttended
                              ? Color(0xFFD9D9D9)
                              : Color(0xFF8C8C8C),
                        ),
                      ),
                    ),
                    // Date number
                    Container(
                      height: 25.h,
                      alignment: Alignment.center,
                      child: Text(
                        _formatDateDisplay(date),
                        style: TextStyle(
                          fontSize: 17.sp,
                          fontWeight: hasState ? FontWeight.bold : FontWeight.w500,
                          color: isAttended
                              ? AppColors.white
                              : Color(0xFF434343),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      );
    });
  }

  /// Format date display - show month for first day of month
  /// Format hiển thị ngày - hiển thị tháng cho ngày đầu tháng
  String _formatDateDisplay(DateTime date) {
    if (date.day == 1) {
      // Ngày đầu tháng, hiển thị kèm tháng: "1/11"
      return '${date.day}/${date.month}';
    } else {
      // Ngày khác, chỉ hiển thị ngày: "27"
      return '${date.day}';
    }
  }

  /// Get background color for calendar date
  /// Lấy màu nền cho ngày trong lịch
  Color _getDateBackgroundColor(bool isToday, bool isAttended, bool isSelected, bool isCurrentMonth) {
    if (!isCurrentMonth) return Colors.transparent;
    if (isAttended) return Color(0xFF3538CD); // Màu tím đậm cho ngày đã điểm danh
    if (isToday || isSelected) return Color(0xFFEEF4FF); // Màu tím nhạt cho ngày hôm nay hoặc được chọn
    return Colors.transparent;
  }
}