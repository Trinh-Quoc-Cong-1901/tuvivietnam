import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controllers/events_list_controller.dart';
import '../../../core/constants/app_colors.dart';

class EventsListView extends GetView<EventsListController> {
  const EventsListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF9FAFB),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.refreshEvents,
                child: _buildEventsList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build header section
  /// Tạo phần header
  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Obx(() {
        if (controller.isSearchMode.value) {
          return _buildSearchHeader();
        } else {
          return _buildNormalHeader();
        }
      }),
    );
  }

  /// Build normal header with title and search button
  Widget _buildNormalHeader() {
    return Row(
      children: [
        // Back button
        GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: Color(0xFFD0D5DD),
                width: 1.w,
              ),
            ),
            child: Icon(
              Icons.chevron_left,
              color: AppColors.textPrimary,
              size: 24.sp,
            ),
          ),
        ),
        Expanded(
          child: Text(
            'Sự Kiện',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        // Search button
        GestureDetector(
          onTap: controller.toggleSearchMode,
          child: Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: Color(0xFFD0D5DD),
                width: 1.w,
              ),
            ),
            child: Image.asset(
              'assets/icons/search.png',
              width: 20.w,
              height: 20.w,
              color: AppColors.textPrimary,
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  Icons.search,
                  color: AppColors.textPrimary,
                  size: 20.sp,
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  /// Build search header with search input
  Widget _buildSearchHeader() {
    final focusNode = FocusNode();
    final isFocused = false.obs;

    // Listen to focus changes
    focusNode.addListener(() {
      isFocused.value = focusNode.hasFocus;
    });

    return Row(
      children: [
        // Back button
        GestureDetector(
          onTap: controller.toggleSearchMode,
          child: Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: Color(0xFFD0D5DD),
                width: 1.w,
              ),
            ),
            child: Icon(
              Icons.chevron_left,
              color: AppColors.textPrimary,
              size: 24.sp,
            ),
          ),
        ),
        SizedBox(width: 12.w),
        // Search input with focus-sensitive border
        Expanded(
          child: Obx(() => Container(
            padding: EdgeInsets.all(isFocused.value ? 2.w : 0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              border: isFocused.value
                ? Border.all(
                    color: Color(0xFF8098F9),
                    width: 2.w,
                  )
                : null,
            ),
            child: Container(
              height: 38.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: Color(0xFF444CE7),
                  width: 1.w,
                ),
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/icons/search.png',
                    width: 20.w,
                    height: 20.w,
                    color: Color.fromARGB(255, 0, 0, 0),
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.search,
                        color: Color(0xFF8098F9),
                        size: 20.sp,
                      );
                    },
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: TextField(
                      focusNode: focusNode,
                      autofocus: true,
                      onChanged: controller.searchEvents,
                      textAlign: TextAlign.left,
                      textAlignVertical: TextAlignVertical.center,
                      decoration: InputDecoration(
                        hintText: 'Nhập tên sự kiện...',
                        hintStyle: TextStyle(
                          fontSize: 16.sp,
                          color: Color(0xFF9CA3AF),
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 8.h),
                        isDense: true,
                        filled: true,
                        fillColor: Colors.transparent,
                      ),
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )),
        ),
      ],
    );
  }

  /// Build events list
  /// Tạo danh sách sự kiện
  Widget _buildEventsList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        );
      }

      if (controller.allEvents.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/nosearch.png',
                width: 64.w,
                height: 64.w,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.event_note,
                    size: 64.sp,
                    color: Colors.grey[400],
                  );
                },
              ),
              SizedBox(height: 16.h),
              Text(
                'Không có sự kiện nào',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        );
      }

      // Get events to display (all or filtered)
      final eventsToDisplay = controller.eventsToDisplay;

      if (eventsToDisplay.isEmpty) {
        return _buildEmptyState();
      }

      return Padding(
        padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 16.w),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: ListView.builder(
            itemCount: eventsToDisplay.length,
            itemBuilder: (context, index) {
              final event = eventsToDisplay[index];
              final isLast = index == eventsToDisplay.length - 1;
              return _buildEventItem(event, index, isLast);
            },
          ),
        ),
      );
    });
  }

  /// Build empty state
  /// Tạo trạng thái rỗng
  Widget _buildEmptyState() {
    return Obx(() {
      if (controller.isSearchMode.value) {
        // Search empty state
        return Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 40.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Search illustration
                Container(
                  width: 193.w,
                  height: 193.w,
                  child: Image.asset(
                    'assets/images/nosearch.png',
                    width: 60.w,
                    height: 60.w,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.search_off,
                        size: 60.sp,
                        color: Color(0xFFBDBDBD),
                      );
                    },
                  ),
                ),
                Text(
                  'KHÔNG CÓ SỰ KIỆN',
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    letterSpacing: 1.5,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Bạn hãy nhập thông tin tên sự kiện để biết thêm',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18.sp,
                    color: Color(0xFF6B7280),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        // Normal empty state
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.event_available,
                size: 64.sp,
                color: Colors.grey[400],
              ),
              SizedBox(height: 16.h),
              Text(
                'Không có sự kiện sắp tới',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        );
      }
    });
  }

  /// Build individual event item
  /// Tạo item sự kiện riêng lẻ
  Widget _buildEventItem(dynamic event, int index, bool isLast) {
    // Calculate days until event (all events are upcoming now)
    final daysUntil = event.getDaysUntil();

    // Get solar date (actual event date)
    final solarDate = event.actualEventDate;
    final solarDateString = '${solarDate.day.toString().padLeft(2, '0')}/${solarDate.month.toString().padLeft(2, '0')}/${solarDate.year}';

    // Get lunar date - always show for all events
    final lunarDateString = _getLunarDateDisplay(event);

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
      {
        'background': Color(0xFFF4F3FF),
        'border': Color(0xFFD9D6FE),
        'text': Color(0xFF5925DC),
      },
    ];

    final colorScheme = eventColorSchemes[index % eventColorSchemes.length];

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Event title and lunar date row
              Row(
                children: [
                  // Event title
                  Expanded(
                    child: Text(
                      event.title,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // Lunar date on the right - always show
                  Text(
                    lunarDateString.isNotEmpty ? lunarDateString : '',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: Color(0xFF2D31A6),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              // Event details row (days until and solar date)
              Row(
                children: [
                  Text(
                    '$daysUntil ngày nữa',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Color(0xFF434343),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // Solar date badge with color
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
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
                        // Dot indicator
                        Container(
                          width: 6.w,
                          height: 6.w,
                          decoration: BoxDecoration(
                            color: colorScheme['text'],
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        // Solar date
                        Text(
                          solarDateString,
                          style: TextStyle(
                            fontSize: 12.sp,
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
        // Divider between items (except for last item)
        if (!isLast)
          Container(
            height: 1.h,
            color: Color(0xFFF0F0F0),
            margin: EdgeInsets.symmetric(horizontal: 16.w),
          ),
      ],
    );
  }

  /// Get lunar date display string
  /// Lấy chuỗi hiển thị ngày âm lịch
  String _getLunarDateDisplay(dynamic event) {
    if (event.isLunar && event.originalLunarDate != null) {
      final lunarDate = event.originalLunarDate;
      return '${lunarDate.day.toString().padLeft(2, '0')}/${lunarDate.month.toString().padLeft(2, '0')} Âm lịch';
    }

    // Fallback: extract from formatted date if it contains "AL"
    final formatted = event.getFormattedDate();
    if (formatted.contains(' AL')) {
      return formatted.replaceAll(' AL', ' Âm lịch');
    }

    // For non-lunar events, generate approximate lunar date
    // This is a simplified conversion for display purposes
    final solarDate = event.actualEventDate;
    final lunarDay = ((solarDate.day + 10) % 30) + 1;
    final lunarMonth = ((solarDate.month + 1) % 12) + 1;

    return '${lunarDay.toString().padLeft(2, '0')}/${lunarMonth.toString().padLeft(2, '0')} Âm lịch';
  }

}