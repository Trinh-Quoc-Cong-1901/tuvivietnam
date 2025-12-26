import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/utilities_controller.dart';
import '../../../core/constants/app_colors.dart';
import 'progress_section_widget.dart';

/// Full Calendar Dialog
/// Dialog hiển thị calendar đầy đủ khi ấn zoom
class FullCalendarDialog extends StatelessWidget {
  final UtilitiesController controller;

  const FullCalendarDialog({super.key, required this.controller});

  /// Show the full calendar dialog
  static void show(UtilitiesController controller) {
    Get.dialog(
      Stack(
        children: [
          // Transparent barrier that covers the entire screen
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(color: Colors.black.withValues(alpha: 0.5)),
            ),
          ),
          // Dialog content
          Center(child: FullCalendarDialog(controller: controller)),
        ],
      ),
      barrierDismissible: true,
      barrierColor: Colors.transparent, // We handle the barrier ourselves
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      child: Material(
        color: Colors.transparent,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            // Main content
            Container(
              margin: EdgeInsets.only(top: 24.h),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(
                  12.w,
                ), // Giảm padding để dialog nhỏ gọn hơn
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 6.h),
                    // Space for header
                    SizedBox(height: 28.h),
                    ProgressSectionWidget(
                      controller: controller,
                      textColor: AppColors.textPrimary,
                      progressBackgroundColor: Color(0xFFF0F0F0),
                    ),
                    SizedBox(height: 6.h),
                    _buildCalendarHeader(),
                    SizedBox(height: 6.h),
                    _buildFullCalendarGrid(),
                    SizedBox(height: 12.h),
                    _buildPremiumButton(),
                    SizedBox(height: 4.h),
                  ],
                ),
              ),
            ),
            // Header positioned at the top
            Positioned(top: 0, left: 0, right: 0, child: _buildDialogHeader()),
          ],
        ),
      ),
    );
  }

  /// Build dialog header
  /// Tạo header của dialog
  Widget _buildDialogHeader() {
    return Stack(
      children: [
        // Background image
        ClipRRect(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            topRight: Radius.circular(20.r),
          ),
          child: Image.asset(
            'assets/images/diemdanh.png',
            width: double.infinity,
            height: 70.h,
          ),
        ),
        // Text overlay
        Container(
          height: 68.h,
          alignment: Alignment.center,
          child: Text(
            'Điểm danh nhận lá số',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1B1D4E),
            ),
          ),
        ),
      ],
    );
  }

  /// Build calendar header
  /// Tạo header calendar với navigation
  Widget _buildCalendarHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Obx(
          () => Text(
            controller.formattedMonthYearFull,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: controller.previousMonthFull,
              icon: Icon(
                Icons.chevron_left,
                color: AppColors.textPrimary,
                size: 24.sp,
              ),
            ),
            IconButton(
              onPressed: controller.nextMonthFull,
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
  }

  /// Build full calendar grid
  /// Tạo lưới calendar đầy đủ (toàn bộ tháng)
  Widget _buildFullCalendarGrid() {
    const weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

    return Column(
      children: [
        // Weekday headers
        Row(
          children: weekdays
              .map(
                (day) => Expanded(
                  child: Container(
                    alignment: Alignment.center,
                    child: Text(
                      day,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF8C8C8C),
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        SizedBox(height: 4.h),
        // Calendar days grid
        Obx(() => _buildCalendarDaysGrid()),
      ],
    );
  }

  /// Build calendar days grid
  /// Tạo lưới các ngày trong tháng
  Widget _buildCalendarDaysGrid() {
    // Get all days in current month view
    final firstDayOfMonth = DateTime(
      controller.currentMonth.value.year,
      controller.currentMonth.value.month,
      1,
    );
    final lastDayOfMonth = DateTime(
      controller.currentMonth.value.year,
      controller.currentMonth.value.month + 1,
      0,
    );

    // Calculate starting day (Monday = 1, Sunday = 7)
    int firstWeekday = firstDayOfMonth.weekday;

    // Create list of all days to display
    List<DateTime?> allDays = [];

    // Add empty spaces for days before month starts
    for (int i = 1; i < firstWeekday; i++) {
      allDays.add(null);
    }

    // Add all days of the month
    for (int day = 1; day <= lastDayOfMonth.day; day++) {
      allDays.add(
        DateTime(
          controller.currentMonth.value.year,
          controller.currentMonth.value.month,
          day,
        ),
      );
    }

    // Build grid rows
    List<Widget> rows = [];
    for (int i = 0; i < allDays.length; i += 7) {
      List<DateTime?> weekDays = allDays.sublist(
        i,
        i + 7 > allDays.length ? allDays.length : i + 7,
      );

      // Fill remaining days in week with nulls
      while (weekDays.length < 7) {
        weekDays.add(null);
      }

      rows.add(
        Row(
          children: weekDays
              .map((date) => Expanded(child: _buildCalendarDay(date)))
              .toList(),
        ),
      );
    }

    return Column(children: rows);
  }

  /// Build individual calendar day
  /// Tạo từng ngày trong calendar
  Widget _buildCalendarDay(DateTime? date) {
    if (date == null) {
      return Container(height: 40.h);
    }

    final isToday = controller.isToday(date);
    final isAttended = controller.isDateAttended(date);
    final isCurrentMonth = date.month == controller.currentMonth.value.month;

    return GestureDetector(
      onTap: () => controller.markAttendanceForDate(date),
      child: Container(
        height: 35.h,
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isAttended
              ? Color(0xFF3538CD)
              : isToday
              ? Color(0xFFEEF4FF)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
          border: isToday && !isAttended
              ? Border.all(color: Color(0xFF8098F9), width: 1.w)
              : null,
        ),
        child: Text(
          '${date.day}',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: isAttended || isToday
                ? FontWeight.bold
                : FontWeight.w500,
            color: isAttended
                ? AppColors.white
                : isCurrentMonth
                ? AppColors.textPrimary
                : Colors.grey,
          ),
        ),
      ),
    );
  }

  /// Build premium button
  /// Tạo button đăng ký premium
  Widget _buildPremiumButton() {
    return SizedBox(
      width: 255.w,
      child: GestureDetector(
        onTap: controller.markAttendanceForToday,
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
    );
  }
}
