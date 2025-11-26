import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controllers/utilities_controller.dart';
import '../../../core/constants/app_colors.dart';

class UtilitiesView extends GetView<UtilitiesController> {
  const UtilitiesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: RefreshIndicator(
        onRefresh: controller.refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Stack(
            children: [
              // Layer 1: Pattern background image
              Positioned(
                top: 68.h,
                left: 0,
                right: 0,
                child: Image.asset(
                  'assets/images/pattern.png',
                  width: double.infinity,
                  height: 820.h,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 300.h,
                      color: AppColors.primary,
                    );
                  },
                ),
              ),
              // Layer 2: Background hình tròn lớn
              Positioned(
                top: 229.h, // Điều chỉnh để phù hợp với header mới
                left: -586.5.w,
                child: Container(
                  width: 1546.w,
                  height: 1546.w,
                  decoration: BoxDecoration(
                    color: Color(0xFFF9FAFB),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              // Layer 3: Main content column (trên cùng)
              Column(
                children: [
                  _buildHeaderSection(),
                  _buildCalendarSection(),
                  _buildQuotesSection(),
                  _buildUpcomingEventsSection(),
                  _buildHoroscopeSection(),
                  SizedBox(height: 20.h),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build header section với background tím
  /// Tạo phần header có thể cuộn
  Widget _buildHeaderSection() {
    return Container(
      width: double.infinity,
      color: Colors.transparent,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tiện Ích',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
              SizedBox(height: 12.h),
              // Medal icon and progress section
              Obx(() {
                return Row(
                  children: [
                    // Medal/Trophy icon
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
                          // Progress bar with icon outside
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Progress bar container
                              Container(
                                height: 8.h,
                                width: 241.w,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12.r),
                                  color: AppColors.white.withValues(alpha: 0.3),
                                ),
                                child: LinearProgressIndicator(
                                  value: controller.attendanceProgress.value,
                                  backgroundColor: AppColors.white,
                                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFAC414)),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              // Icon that follows progress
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
                                        color: AppColors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    TextSpan(
                                      text: '${controller.attendanceCount.value}/${controller.totalAttendanceTarget.value}',
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        color: AppColors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' lá số',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: AppColors.white,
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
              }),
              SizedBox(height: 12.h),
              // Description text
              Text(
                'Điểm danh 20 ngày trong tháng bạn sẽ nhận\nđược 1 lá số tử vi miễn phí kèm luận giải',
                style: TextStyle(
                  fontSize: 15.sp,
                  color: AppColors.white,
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build calendar section
  /// Tạo phần lịch
  Widget _buildCalendarSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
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
      child: Column(
        children: [
          // Custom Banner Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: _buildCheckinBanner(),
          ),
          // Calendar content
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                _buildCalendarHeader(),
                SizedBox(height: 12.h),
                _buildCalendarGrid(),
                SizedBox(height: 16.h),
                // Attendance button
                SizedBox(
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
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build custom checkin banner
  Widget _buildCheckinBanner() {
    return CustomPaint(
      painter: _BannerPainter(),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 28.w),
        child: Text(
          "Điểm danh nhận lá số",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1B1D4E),
          ),
        ),
      ),
    );
  }

  /// Build calendar header with navigation
  /// Tạo header lịch với navigation
  Widget _buildCalendarHeader() {
    return Obx(() {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          // Mũi tên ở bên phải
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: controller.previousMonth,
                icon: Icon(
                  Icons.chevron_left,
                  color: AppColors.textPrimary,
                  size: 28.sp,
                ),
              ),
              IconButton(
                onPressed: controller.nextMonth,
                icon: Icon(
                  Icons.chevron_right,
                  color: AppColors.textPrimary,
                  size: 28.sp,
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
                margin: EdgeInsets.symmetric(horizontal: 6.w),
                padding: EdgeInsets.symmetric(vertical: 4.h),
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
                        '${date.day}',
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

  /// Get background color for calendar date
  /// Lấy màu nền cho ngày trong lịch
  Color _getDateBackgroundColor(bool isToday, bool isAttended, bool isSelected, bool isCurrentMonth) {
    if (!isCurrentMonth) return Colors.transparent;
    if (isAttended) return Color(0xFF3538CD); // Màu tím đậm cho ngày đã điểm danh
    if (isToday || isSelected) return Color(0xFFEEF4FF); // Màu tím nhạt cho ngày hôm nay hoặc được chọn
    return Colors.transparent;
  }

  /// Build quotes section
  /// Tạo phần danh ngôn
  Widget _buildQuotesSection() {
    return Container(
      margin: EdgeInsets.all(16.w),
      child: Column(
        children: [
          // Quote text
          Text(
            'Cuộc sống đầy áp những việc không như ý, chúng ta chẳng thể nào né tránh. Điều duy nhất có thể làm là thay đổi góc nhìn về nó.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18.sp,
              fontStyle: FontStyle.italic,
              color: AppColors.textPrimary,
              height: 1.5,
              fontWeight: FontWeight.w400,
              fontFamily: 'Times New Roman',
            ),
          ),
        ],
      ),
    );
  }

  /// Build upcoming events section
  /// Tạo phần sự kiện sắp tới
  Widget _buildUpcomingEventsSection() {
    return Container(
      margin: EdgeInsets.all(16.w),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sự kiện sắp tới',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              GestureDetector(
                onTap: () => Get.toNamed('/events-list'),
                child: Text(
                  'Xem tất cả',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Color(0xFF2D31A6),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          // Khung ngoài với radius 12px
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12.r),
              
            ),
            child: Obx(() {
              if (controller.isLoadingEvents.value) {
                return Container(
                  height: 100.h,
                  alignment: Alignment.center,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                );
              }

              return Column(
                children: controller.upcomingEvents.asMap().entries.map((entry) {
                  final index = entry.key;
                  final event = entry.value;

                  // Định nghĩa màu cho từng event
                  final eventColorSchemes = [
                    {
                      'background': Color(0xFFECFDF3),
                      'border': Color(0xFFABEFC6),
                      'text': Color(0xFF067647),
                    },
                    {
                      'background': Color(0xFFF0F9FF),
                      'border': Color(0xFFB9E6FE),
                      'text': Color(0xFF026AA2),
                    },
                    {
                      'background': Color(0xFFFDF2FA),
                      'border': Color(0xFFFCCEEE),
                      'text': Color(0xFFC11574),
                    },
                  ];
                  final colorScheme = eventColorSchemes[index % eventColorSchemes.length];

                  return Container(
                    padding: EdgeInsets.all(12.w),

                    child: Row(
                      children: [
                        // Border màu bên trái với bo góc 4px chỉ ở trên và dưới bên trái
                        Container(
                          width: 4.w,
                          height: 55.h,
                          decoration: BoxDecoration(
                            color: colorScheme['border'],
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(4.r),
                              bottomLeft: Radius.circular(4.r),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        // Content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event.title,
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Row(
                                children: [
                                  Text(
                                    '${event.daysLeft} ngày nữa',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: Color(0xFF434343),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  // Dấu chấm và ngày trong một khối
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 6.w,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colorScheme['background'],
                                      borderRadius: BorderRadius.circular(16.r),
                                      border: Border.all(
                                        color: colorScheme['border']!,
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
                                            color: colorScheme['text'],
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        SizedBox(width: 6.w),
                                        Text(
                                          event.formattedDate,
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            color: colorScheme['text'],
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
                    ),
                  );
                }).toList(),
              );
            }),
          ),
        ],
      ),
    );
  }

  /// Build horoscope section
  /// Tạo phần tử vi hôm nay
  Widget _buildHoroscopeSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tử vi hôm nay',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16.r),
              
            ),
            child: Obx(() {
              if (controller.isLoadingHoroscope.value) {
                return Container(
                  height: 100.h,
                  alignment: Alignment.center,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                );
              }

              final horoscope = controller.horoscopeInfo.value;
              if (horoscope == null) return SizedBox();

              return Column(
                children: [
                  _buildHoroscopeUserInfo(horoscope),
                  SizedBox(height: 20.h),
                  _buildHoroscopeShouldDo(horoscope.shouldDo),
                  SizedBox(height: 20.h),
                  _buildHoroscopeShouldNotDo(horoscope.shouldNotDo),
                  SizedBox(height: 20.h),
                  _buildHoroscopeLuckyColors(),
                  SizedBox(height: 20.h),
                  _buildHoroscopeLuckyNumbers(horoscope.luckyNumbers),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  /// Build horoscope user info
  /// Tạo thông tin người dùng trong tử vi
  Widget _buildHoroscopeUserInfo(HoroscopeInfo horoscope) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Color(0xFFEEF4FF), // Background xanh nhạt
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.primary,), // Viền xanh
      ),
      child: Stack(
        children: [
          // Main content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                horoscope.name,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 8.h),
              Container(
                height: 1.h,
                color: Color(0xFFC7D7FE),
              ),
              SizedBox(height: 8.h),
              Text(
                '${horoscope.birthDate} - ${horoscope.zodiacInfo}',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Color(0xFF434343),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          // Check icon at top right
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                color: Color(0xFFFAC414), // Màu vàng
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check,
                color: Colors.white,
                size: 18.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build should do section
  /// Tạo phần việc nên làm
  Widget _buildHoroscopeShouldDo(List<String> shouldDo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Việc nên làm:',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        ...shouldDo.map((item) => Padding(
          padding: EdgeInsets.only(bottom: 8.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 6.w,
                height: 6.w,
                margin: EdgeInsets.only(top: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.textPrimary,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  item,
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: AppColors.textPrimary,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  /// Build should not do section
  /// Tạo phần việc không nên làm
  Widget _buildHoroscopeShouldNotDo(List<String> shouldNotDo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Việc không nên làm:',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        ...shouldNotDo.map((item) => Padding(
          padding: EdgeInsets.only(bottom: 8.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 6.w,
                height: 6.w,
                margin: EdgeInsets.only(top: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.textPrimary,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  item,
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: AppColors.textPrimary,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  /// Build lucky colors section
  /// Tạo phần màu hợp
  Widget _buildHoroscopeLuckyColors() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Màu hợp:',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: Colors.purple,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 16.w),
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: Colors.cyan,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build lucky numbers section
  /// Tạo phần các số may mắn
  Widget _buildHoroscopeLuckyNumbers(List<int> luckyNumbers) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Các số may mắn:',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          children: luckyNumbers.map((number) {
            return Container(
              margin: EdgeInsets.only(right: 12.w),
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Color(0xFF8098F9), width: 2.w),
              ),
              alignment: Alignment.center,
              child: Text(
                '$number',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF8098F9),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _BannerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF7F3C2) // vàng nhạt giống ảnh
      ..style = PaintingStyle.fill;

    final path = Path();

    const double curveHeight = 14;     // độ cong phần trên
    const double sideCut = 18;         // độ vát hai bên

    // BẮT ĐẦU VẼ SHAPE
    path.moveTo(sideCut, 0);

    // Cong phần trên
    path.quadraticBezierTo(
      size.width / 2, -curveHeight, // đỉnh cong
      size.width - sideCut, 0,
    );

    // Góc phải vát
    path.lineTo(size.width, size.height * 0.65);
    path.lineTo(size.width - sideCut, size.height);

    // Đáy
    path.lineTo(sideCut, size.height);

    // Góc trái vát
    path.lineTo(0, size.height * 0.65);

    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}