import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/services/event_api_service.dart';
import '../../../data/models/event_model.dart' as models;

/// Models for utilities screen data
/// Models cho dữ liệu màn hình tiện ích

class UpcomingEvent {
  final String title;
  final int daysLeft;
  final DateTime date;
  final String formattedDate;
  final bool isLunar;

  UpcomingEvent({
    required this.title,
    required this.daysLeft,
    required this.date,
    required this.formattedDate,
    this.isLunar = false,
  });
}

class HoroscopeInfo {
  final String name;
  final String birthDate;
  final String zodiacInfo;
  final List<String> shouldDo;
  final List<String> shouldNotDo;
  final List<int> luckyNumbers;

  HoroscopeInfo({
    required this.name,
    required this.birthDate,
    required this.zodiacInfo,
    required this.shouldDo,
    required this.shouldNotDo,
    required this.luckyNumbers,
  });
}

/// Utilities controller for features screen
/// Controller cho màn hình tiện ích
class UtilitiesController extends GetxController {
  // Điểm danh progress
  final attendanceProgress = 0.0.obs; // Progress từ 0.0 đến 1.0
  final attendanceCount = 0.obs; // Số ngày đã điểm danh
  final totalAttendanceTarget = 20.obs; // Tổng số ngày cần điểm danh

  // Calendar data
  final selectedDate = DateTime.now().obs;
  final currentMonth = DateTime.now().obs;
  final attendedDates = <DateTime>[].obs; // Danh sách ngày đã điểm danh

  // Upcoming events
  final upcomingEvents = <UpcomingEvent>[].obs;

  // Horoscope data
  final horoscopeInfo = Rx<HoroscopeInfo?>(null);

  // Loading states
  final isLoadingEvents = false.obs;
  final isLoadingHoroscope = false.obs;

  // Event API service
  late final EventApiService _eventApiService;

  @override
  void onInit() {
    super.onInit();
    _eventApiService = EventApiService();
    initializeData();

    // Test API sau 2 giây
    Future.delayed(Duration(seconds: 2), () {
      testApiCall();
    });
  }

  /// Initialize all data when controller loads
  /// Khởi tạo tất cả dữ liệu khi controller load
  Future<void> initializeData() async {
    updateAttendanceProgress();
    await initializeAttendedDates();
    loadUpcomingEvents();
    loadHoroscopeData();
  }

  /// Update attendance progress based on current count
  /// Cập nhật tiến độ điểm danh dựa trên số ngày hiện tại
  void updateAttendanceProgress() {
    attendanceProgress.value = attendanceCount.value / totalAttendanceTarget.value;
  }

  /// Initialize attended dates (load from storage)
  /// Khởi tạo các ngày đã điểm danh (tải từ bộ nhớ)
  Future<void> initializeAttendedDates() async {
    await loadAttendanceDates();
  }

  /// Save attendance dates to local storage
  /// Lưu các ngày điểm danh vào bộ nhớ cục bộ
  Future<void> saveAttendanceDates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final attendedDateStrings = attendedDates.map((date) => date.toIso8601String()).toList();
      await prefs.setStringList('attended_dates', attendedDateStrings);
      await prefs.setInt('attendance_count', attendanceCount.value);
    } catch (e) {
      print('Error saving attendance dates: $e');
    }
  }

  /// Load attendance dates from local storage
  /// Tải các ngày điểm danh từ bộ nhớ cục bộ
  Future<void> loadAttendanceDates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final attendedDateStrings = prefs.getStringList('attended_dates') ?? [];

      final dates = attendedDateStrings.map((dateString) => DateTime.parse(dateString)).toList();
      attendedDates.assignAll(dates);

      // Load attendance count from storage, fallback to dates length if not found
      final savedCount = prefs.getInt('attendance_count') ?? dates.length;
      attendanceCount.value = savedCount;
      updateAttendanceProgress();
    } catch (e) {
      print('Error loading attendance dates: $e');
      // If loading fails, use empty list
      attendedDates.clear();
      attendanceCount.value = 0;
      updateAttendanceProgress();
    }
  }

  /// Load upcoming events data from API
  /// Tải dữ liệu các sự kiện sắp tới từ API
  Future<void> loadUpcomingEvents() async {
    try {
      isLoadingEvents.value = true;
      print('🔄 Loading upcoming events from API...');

      // Fetch events from API
      final apiEvents = await _eventApiService.fetchUpcomingEvents(limit: 10);
      print('📊 API returned ${apiEvents.length} events');

      if (apiEvents.isNotEmpty) {
        // Convert API events to UpcomingEvent format
        final events = apiEvents.map((apiEvent) {
          print('📅 Processing event: ${apiEvent.title} - Original: ${apiEvent.eventDate} - Actual: ${apiEvent.actualEventDate} - IsUpcoming: ${apiEvent.isUpcoming}');
          return UpcomingEvent(
            title: apiEvent.title,
            daysLeft: apiEvent.getDaysUntil(),
            date: apiEvent.actualEventDate, // Use actual event date for annual events
            formattedDate: apiEvent.getFormattedDate(),
            isLunar: apiEvent.isLunar,
          );
        }).toList();

        upcomingEvents.assignAll(events);
        print('✅ Successfully loaded ${events.length} upcoming events');
      } else {
        print('⚠️ No upcoming events found from API');
        upcomingEvents.clear(); // Clear if no events from API
      }
    } catch (e) {
      print('❌ Error loading upcoming events: $e');
      upcomingEvents.clear(); // Clear if API fails

      Get.snackbar(
        'Lỗi',
        'Không thể tải dữ liệu sự kiện. Vui lòng thử lại.',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoadingEvents.value = false;
    }
  }


  /// Load horoscope data for current user
  /// Tải dữ liệu tử vi cho người dùng hiện tại
  Future<void> loadHoroscopeData() async {
    try {
      isLoadingHoroscope.value = true;

      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 500));

      horoscopeInfo.value = HoroscopeInfo(
        name: 'Nguyễn Thuỳ Trang',
        birthDate: '03/06/2002',
        zodiacInfo: 'Giáp Ngọ',
        shouldDo: [
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
          'Quisque eu purus eros. Ut eu metus risus.',
        ],
        shouldNotDo: [
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
          'Quisque eu purus eros. Ut eu metus risus.',
        ],
        luckyNumbers: [3, 7, 9],
      );
    } catch (e) {
      Get.snackbar(
        'Lỗi tải dữ liệu',
        'Không thể tải thông tin tử vi. Vui lòng thử lại.',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoadingHoroscope.value = false;
    }
  }

  /// Handle date selection in calendar
  /// Xử lý chọn ngày trong lịch
  void selectDate(DateTime date) {
    selectedDate.value = date;
  }

  /// Navigate to previous month
  /// Chuyển sang tháng trước
  void previousMonth() {
    currentMonth.value = DateTime(
      currentMonth.value.year,
      currentMonth.value.month - 1,
    );
  }

  /// Navigate to next month
  /// Chuyển sang tháng sau
  void nextMonth() {
    currentMonth.value = DateTime(
      currentMonth.value.year,
      currentMonth.value.month + 1,
    );
  }

  /// Check if a date is attended
  /// Kiểm tra xem ngày có được điểm danh không
  bool isDateAttended(DateTime date) {
    return attendedDates.any((attendedDate) =>
        attendedDate.year == date.year &&
        attendedDate.month == date.month &&
        attendedDate.day == date.day);
  }

  /// Check if a date is today
  /// Kiểm tra xem ngày có phải hôm nay không
  bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Check if a date is selected
  /// Kiểm tra xem ngày có được chọn không
  bool isDateSelected(DateTime date) {
    return selectedDate.value.year == date.year &&
        selectedDate.value.month == date.month &&
        selectedDate.value.day == date.day;
  }

  /// Mark attendance for today
  /// Điểm danh cho hôm nay
  Future<void> markAttendanceForToday() async {
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);

    if (!isDateAttended(todayOnly)) {
      attendedDates.add(todayOnly);
      attendanceCount.value = attendanceCount.value + 1;
      updateAttendanceProgress();

      // Save to storage
      await saveAttendanceDates();

      Get.snackbar(
        'Điểm danh thành công',
        'Bạn đã điểm danh cho ngày hôm nay!',
        snackPosition: SnackPosition.TOP,
      );
    } else {
      Get.snackbar(
        'Đã điểm danh',
        'Bạn đã điểm danh cho ngày hôm nay rồi!',
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  /// Mark attendance for specific date
  /// Điểm danh cho ngày cụ thể
  Future<void> markAttendanceForDate(DateTime date) async {
    final dateOnly = DateTime(date.year, date.month, date.day);
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);

    // Chỉ cho phép điểm danh cho ngày hôm nay
    if (dateOnly != todayOnly) {
      Get.snackbar(
        'Không thể điểm danh',
        'Chỉ có thể điểm danh cho ngày hôm nay!',
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (!isDateAttended(dateOnly)) {
      attendedDates.add(dateOnly);
      attendanceCount.value = attendanceCount.value + 1;
      updateAttendanceProgress();

      // Save to storage
      await saveAttendanceDates();

      Get.snackbar(
        'Điểm danh thành công',
        'Bạn đã điểm danh cho ngày ${date.day}/${date.month}!',
        snackPosition: SnackPosition.TOP,
      );
    } else {
      Get.snackbar(
        'Đã điểm danh',
        'Bạn đã điểm danh cho ngày ${date.day}/${date.month} rồi!',
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  /// Refresh all data
  /// Làm mới tất cả dữ liệu
  Future<void> refreshData() async {
    await Future.wait([
      loadUpcomingEvents(),
      loadHoroscopeData(),
    ]);
  }

  /// Get formatted month year string
  /// Lấy chuỗi tháng năm đã format
  String get formattedMonthYear {
    final months = [
      'Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4', 'Tháng 5', 'Tháng 6',
      'Tháng 7', 'Tháng 8', 'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12'
    ];
    return '${months[currentMonth.value.month - 1]} ${currentMonth.value.year}';
  }

  /// Get days in current week
  /// Lấy các ngày trong tuần hiện tại
  List<DateTime> get daysInCurrentWeek {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Tìm ngày đầu tuần (Thứ 2)
    final mondayOffset = today.weekday - 1; // Monday = 1, so offset 0 for Monday
    final startOfWeek = today.subtract(Duration(days: mondayOffset));

    // Tạo list 7 ngày trong tuần
    final days = <DateTime>[];
    for (int i = 0; i < 7; i++) {
      days.add(startOfWeek.add(Duration(days: i)));
    }

    return days;
  }

  /// Test API call để debug
  Future<void> testApiCall() async {
    print('🧪 Testing API call directly...');
    try {
      final events = await _eventApiService.fetchAllEvents(limit: 5);
      print('🔍 Direct API test result: ${events.length} events');
      for (var event in events) {
        print('📅 Event: ${event.title} - ${event.eventDate} - IsUpcoming: ${event.isUpcoming}');
      }
    } catch (e) {
      print('❌ Direct API test failed: $e');
    }
  }

}