import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/utilities_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/pattern_background.dart';
import '../widgets/tet_countdown_widget.dart';
import '../widgets/horoscope_widget.dart';
import '../widgets/calendar_section_widget.dart';
import '../widgets/progress_section_widget.dart';
import '../widgets/good_days_widget.dart';
import '../../../utils/lunar_service.dart';
import '../../../routes/app_pages.dart';
import '../../events_list/controllers/events_list_controller.dart';
class UtilitiesView extends GetView<UtilitiesController> {
  const UtilitiesView({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      child: RefreshIndicator(
        onRefresh: controller.refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Stack(
            children: [
              // Layer 1: Pattern background image
              PatternBackground.utilities(),
              // Layer 2: Background hình tròn lớn
              PatternBackground.utilitiesCircle(),
              // Layer 3: Main content column (trên cùng)
              Column(
                children: [
                  _buildHeaderSection(),
                  CalendarSectionWidget(controller: controller),
                  _buildQuotesSection(),
                  TetCountdownWidget(controller: controller),
                  GoodDaysWidget(),
                  // Tạm ẩn phần sự kiện sắp tới
                  // _buildUpcomingEventsSection(),
                  // Tạm ẩn phần tử vi hôm nay
                  // HoroscopeWidget(controller: controller),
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
              ProgressSectionWidget(
                controller: controller,
                textColor: AppColors.white,
                progressBackgroundColor: AppColors.white,
              ),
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

  /// Build quotes section
  Widget _buildQuotesSection() {
    return Obx(() {
      if (controller.isLoadingQuotes.value) {
        return Container(
          margin: EdgeInsets.all(16.w),
          height: 100.h,
          alignment: Alignment.center,
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        );
      }

      final quote = controller.dailyQuote.value;
      if (quote == null) return SizedBox();

      return Container(
        margin: EdgeInsets.all(16.w),
        child: Column(
          children: [
            // Quote text
            Text(
              '"${quote.quote}"',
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
            SizedBox(height: 12.h),
            // Author name on the right
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '- ${quote.author} -',
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                  fontFamily: 'Times New Roman',
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  /// Get lunar date string from solar date
  /// Lấy chuỗi ngày âm lịch từ ngày dương lịch
  String _getLunarDateString(DateTime date) {
    try {
      final lunarDate = LunarService.getSolarToLunar(date);
      return '${lunarDate.day.toString().padLeft(2, '0')}/${lunarDate.month.toString().padLeft(2, '0')} Âm lịch';
    } catch (e) {
      // If conversion fails, return empty string
      return '';
    }
  }

  /// Navigate to event countdown for specific event
  /// Điều hướng đến màn hình đếm ngược cho sự kiện cụ thể
  void _navigateToEventCountdown(dynamic upcomingEvent) {
    try {
      // Lấy EventsListController để tìm Event object tương ứng
      final eventsListController = Get.find<EventsListController>();

      // Tìm Event object trong allEvents dựa trên title và date
      final matchedEvent = eventsListController.allEvents.firstWhereOrNull(
        (event) =>
          event.title == upcomingEvent.title &&
          event.actualEventDate.day == upcomingEvent.date.day &&
          event.actualEventDate.month == upcomingEvent.date.month &&
          event.actualEventDate.year == upcomingEvent.date.year,
      );

      if (matchedEvent != null) {
        // Navigate với Event object
        Get.toNamed(Routes.EVENT_COUNTDOWN, arguments: matchedEvent);
      } else {
        // Nếu không tìm thấy, hiển thị thông báo
        Get.snackbar(
          'Lỗi',
          'Không thể tìm thấy thông tin sự kiện',
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Lỗi',
        'Không thể mở đếm ngược sự kiện',
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  /// Build upcoming events section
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
                children: controller.upcomingEvents.take(3).toList().asMap().entries.map((entry) {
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

                  return GestureDetector(
                    onTap: () => _navigateToEventCountdown(event),
                    child: Container(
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
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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


}
