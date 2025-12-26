import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/services/event_api_service.dart';
import '../../../data/models/event_model.dart' as models;
import '../../../core/services/storage_service.dart';
import '../widgets/congratulations_dialog.dart';
import '../../events_list/controllers/events_list_controller.dart';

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

class Quote {
  final String id;
  final String quote;
  final String author;

  Quote({
    required this.id,
    required this.quote,
    required this.author,
  });

  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      id: json['id'] as String,
      quote: json['quote'] as String,
      author: json['author'] as String,
    );
  }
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
  final currentWeekStart = DateTime.now().obs; // Ngày đầu tuần hiện tại
  final attendedDates = <DateTime>[].obs; // Danh sách ngày đã điểm danh

  // Upcoming events
  final upcomingEvents = <UpcomingEvent>[].obs;

  // Horoscope data
  final horoscopeInfo = Rx<HoroscopeInfo?>(null);

  // Loading states
  final isLoadingEvents = false.obs;
  final isLoadingHoroscope = false.obs;
  final isLoadingQuotes = false.obs;

  // Quotes data
  final quotes = <Quote>[].obs;
  final dailyQuote = Rx<Quote?>(null);

  // Tet countdown variables
  final tetCountdownDays = 0.obs;
  final tetCountdownHours = 0.obs;
  final tetCountdownMinutes = 0.obs;
  final tetCountdownSeconds = 0.obs;

  // Good days pinned ids
  final pinnedGoodDaysIds = <String>[].obs;

  // Timer for countdown
  Timer? _countdownTimer;

  // Event API service
  late final EventApiService _eventApiService;

  @override
  void onInit() {
    super.onInit();
    print('🚀 UtilitiesController onInit started');

    _eventApiService = EventApiService();

    // Initialize lightweight data first (non-blocking)
    _initializeCurrentWeek();
    updateAttendanceProgress();
    startTetCountdown();
    refreshPinnedGoodDays();

    // Delay heavy operations to not block navigation
    Future.delayed(const Duration(milliseconds: 500), () {
      print('🔄 Starting delayed initialization...');
      _initializeHeavyData();
    });

    print('✅ UtilitiesController onInit completed (lightweight)');
  }

  void refreshPinnedGoodDays() {
    pinnedGoodDaysIds.assignAll(StorageService.goodDaysPinnedIds);
  }

  /// Initialize current week start to Monday of current week
  /// Khởi tạo đầu tuần hiện tại là thứ 2 của tuần này
  void _initializeCurrentWeek() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Tìm ngày đầu tuần (Thứ 2)
    final mondayOffset = today.weekday - 1; // Monday = 1, so offset 0 for Monday
    final startOfWeek = today.subtract(Duration(days: mondayOffset));

    currentWeekStart.value = startOfWeek;

    // Cập nhật currentMonth để đồng bộ với tuần hiện tại
    currentMonth.value = DateTime(startOfWeek.year, startOfWeek.month);
  }

  /// Initialize heavy data operations that shouldn't block navigation
  Future<void> _initializeHeavyData() async {
    try {
      print('📊 Starting heavy data initialization...');

      // Load data sequentially to avoid overwhelming the system
      await initializeAttendedDates();
      await Future.delayed(const Duration(milliseconds: 100)); // Small pause

      loadUpcomingEvents(); // Run in background
      await Future.delayed(const Duration(milliseconds: 100));

      loadHoroscopeData(); // Run in background
      await Future.delayed(const Duration(milliseconds: 100));

      loadQuotes(); // Run in background

      // Test API after everything else is done
      Future.delayed(const Duration(seconds: 2), () {
        testApiCall();
      });

      print('✅ Heavy data initialization completed');
    } catch (e) {
      print('❌ Error in heavy data initialization: $e');
    }
  }

  /// Initialize all data when controller loads (public method for manual refresh)
  /// Khởi tạo tất cả dữ liệu khi controller load (public method để refresh thủ công)
  Future<void> initializeData() async {
    print('🔄 Manual data initialization started...');
    updateAttendanceProgress();
    await initializeAttendedDates();
    await loadUpcomingEvents();
    await loadHoroscopeData();
    await loadQuotes();
    print('✅ Manual data initialization completed');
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

  /// Load upcoming events data from EventsListController
  /// Tải dữ liệu các sự kiện sắp tới từ EventsListController
  Future<void> loadUpcomingEvents() async {
    try {
      isLoadingEvents.value = true;

      // Lấy EventsListController
      EventsListController eventsListController;
      try {
        eventsListController = Get.find<EventsListController>();
      } catch (e) {
        // Nếu chưa có EventsListController, tạo mới
        eventsListController = Get.put(EventsListController());
        // Đợi controller load data
        await Future.delayed(const Duration(seconds: 2));
      }

      // Đảm bảo data đã được load
      if (eventsListController.allEvents.isEmpty && !eventsListController.isLoading.value) {
        await eventsListController.loadEvents();
      }

      // Lấy 3 sự kiện đầu tiên từ EventsListController
      final upcomingEventsList = eventsListController.upcomingEvents;
      final apiEvents = upcomingEventsList.take(3).toList();

      if (apiEvents.isNotEmpty) {
        // Convert API events to UpcomingEvent format
        final events = apiEvents.map((apiEvent) {
          return UpcomingEvent(
            title: apiEvent.title,
            daysLeft: apiEvent.getDaysUntil(),
            date: apiEvent.actualEventDate, // Use actual event date for annual events
            formattedDate: apiEvent.getFormattedDate(),
            isLunar: apiEvent.isLunar,
          );
        }).toList();

        upcomingEvents.assignAll(events);
      } else {
        upcomingEvents.clear(); // Clear if no events
      }
    } catch (e) {
      upcomingEvents.clear(); // Clear if fails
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

  /// Load quotes from JSON file
  /// Tải danh ngôn từ file JSON
  Future<void> loadQuotes() async {
    try {
      isLoadingQuotes.value = true;

      // Load quotes from JSON file
      final String jsonString = await rootBundle.loadString('assets/data/quotes.json');
      final List<dynamic> jsonList = json.decode(jsonString);

      // Convert to Quote objects
      final List<Quote> loadedQuotes = jsonList.map((json) => Quote.fromJson(json)).toList();
      quotes.assignAll(loadedQuotes);

      // Set daily quote based on current day
      setDailyQuote();
    } catch (e) {
      // Fallback quote if loading fails
      dailyQuote.value = Quote(
        id: '1',
        quote: 'Cuộc sống đầy áp những việc không như ý, chúng ta chẳng thể nào né tránh. Điều duy nhất có thể làm là thay đổi góc nhìn về nó.',
        author: 'Unknown',
      );

      Get.snackbar(
        'Lỗi tải dữ liệu',
        'Không thể tải danh ngôn. Sử dụng danh ngôn mặc định.',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoadingQuotes.value = false;
    }
  }

  /// Set daily quote based on current day
  /// Đặt danh ngôn hàng ngày dựa trên ngày hiện tại
  void setDailyQuote() {
    if (quotes.isEmpty) return;

    // Lấy ngày hiện tại trong năm (1-365/366)
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays + 1;

    // Tính ID quote: bắt đầu từ 1, khi đến 366 thì quay lại 1
    int targetId = dayOfYear;
    if (targetId > 365) {
      targetId = 1; // Khi đến ngày 366 (năm nhuận) thì quay lại ID 1
    }

    // Tìm quote với ID tương ứng
    final targetQuote = quotes.firstWhereOrNull((quote) => quote.id == targetId.toString());

    if (targetQuote != null) {
      dailyQuote.value = targetQuote;
    } else {
      // Nếu không tìm thấy ID chính xác, fallback theo index
      final quoteIndex = (targetId - 1) % quotes.length;
      dailyQuote.value = quotes[quoteIndex];
    }
  }

  /// Handle date selection in calendar
  /// Xử lý chọn ngày trong lịch
  void selectDate(DateTime date) {
    selectedDate.value = date;
  }

  /// Navigate to previous week
  /// Chuyển sang tuần trước
  void previousMonth() {
    currentWeekStart.value = currentWeekStart.value.subtract(Duration(days: 7));

    // Cập nhật currentMonth để đồng bộ với tuần mới
    currentMonth.value = DateTime(currentWeekStart.value.year, currentWeekStart.value.month);
  }

  /// Navigate to next week
  /// Chuyển sang tuần sau
  void nextMonth() {
    currentWeekStart.value = currentWeekStart.value.add(Duration(days: 7));

    // Cập nhật currentMonth để đồng bộ với tuần mới
    currentMonth.value = DateTime(currentWeekStart.value.year, currentWeekStart.value.month);
  }

  /// Navigate to previous month (for full calendar)
  /// Chuyển sang tháng trước (cho full calendar)
  void previousMonthFull() {
    currentMonth.value = DateTime(
      currentMonth.value.year,
      currentMonth.value.month - 1,
    );
  }

  /// Navigate to next month (for full calendar)
  /// Chuyển sang tháng sau (cho full calendar)
  void nextMonthFull() {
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

      // Check if reached 20 days milestone
      if (attendanceCount.value == totalAttendanceTarget.value) {
        // Show congratulations dialog
        Future.delayed(Duration(milliseconds: 500), () {
          CongratulationsDialogHelper.show();
        });
      } else {
        Get.snackbar(
          'Điểm danh thành công',
          'Bạn đã điểm danh cho ngày hôm nay!',
          snackPosition: SnackPosition.TOP,
        );
      }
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
    // Refresh EventsListController first để có dữ liệu mới
    try {
      final eventsListController = Get.find<EventsListController>();
      await eventsListController.refreshEvents();
    } catch (e) {
      // EventsListController chưa có, tạo mới
      Get.put(EventsListController());
    }

    // Sau đó refresh tất cả dữ liệu khác
    await Future.wait([
      loadUpcomingEvents(), // Sẽ lấy dữ liệu mới từ EventsListController
      loadHoroscopeData(),
      loadQuotes(),
    ]);
  }

  /// Get formatted month year string for week display
  /// Lấy chuỗi tháng năm đã format cho hiển thị tuần (chỉ hiển thị tháng của T2)
  String get formattedMonthYear {
    final startOfWeek = currentWeekStart.value; // T2 - ngày đầu tuần

    final months = [
      'Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4', 'Tháng 5', 'Tháng 6',
      'Tháng 7', 'Tháng 8', 'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12'
    ];

    // Chỉ hiển thị tháng năm của ngày T2
    return '${months[startOfWeek.month - 1]} ${startOfWeek.year}';
  }

  /// Get formatted month year string for full calendar display
  /// Lấy chuỗi tháng năm đã format cho hiển thị full calendar
  String get formattedMonthYearFull {
    final months = [
      'Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4', 'Tháng 5', 'Tháng 6',
      'Tháng 7', 'Tháng 8', 'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12'
    ];

    // Hiển thị tháng năm được chọn trong currentMonth
    return '${months[currentMonth.value.month - 1]} ${currentMonth.value.year}';
  }

  /// Get days in current week
  /// Lấy các ngày trong tuần hiện tại
  List<DateTime> get daysInCurrentWeek {
    // Sử dụng currentWeekStart thay vì tính từ hôm nay
    final startOfWeek = currentWeekStart.value;

    // Tạo list 7 ngày trong tuần
    final days = <DateTime>[];
    for (int i = 0; i < 7; i++) {
      days.add(startOfWeek.add(Duration(days: i)));
    }

    return days;
  }

  /// Start Tet countdown timer
  /// Bắt đầu timer đếm ngược Tết
  void startTetCountdown() {
    // Calculate initial countdown
    updateTetCountdown();

    // Start timer to update every second
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      updateTetCountdown();
    });
  }

  /// Update Tet countdown values
  /// Cập nhật các giá trị đếm ngược Tết
  void updateTetCountdown() {
    // Ngày Tết Nguyên Đán 2026 (17/02/2026)
    final tetDate = DateTime(2026, 2, 17);
    final now = DateTime.now();
    final difference = tetDate.difference(now);

    if (difference.isNegative) {
      // Tết đã qua, hiển thị 0
      tetCountdownDays.value = 0;
      tetCountdownHours.value = 0;
      tetCountdownMinutes.value = 0;
      tetCountdownSeconds.value = 0;
      _countdownTimer?.cancel();
    } else {
      tetCountdownDays.value = difference.inDays;
      tetCountdownHours.value = difference.inHours % 24;
      tetCountdownMinutes.value = difference.inMinutes % 60;
      tetCountdownSeconds.value = difference.inSeconds % 60;
    }
  }

  /// Test API call để debug
  Future<void> testApiCall() async {
    print('🧪 Testing API call directly...');
    try {
      // Add timeout to prevent blocking
      final events = await _eventApiService
          .fetchAllEvents(limit: 5)
          .timeout(const Duration(seconds: 10));

      print('🔍 Direct API test result: ${events.length} events');
      for (var event in events) {
        print('📅 Event: ${event.title} - ${event.eventDate} - IsUpcoming: ${event.isUpcoming}');
      }
      print('✅ API test completed successfully');
    } catch (e) {
      print('❌ Direct API test failed (non-critical): $e');
      print('ℹ️ This is a background test, app will continue normally');
    }
  }


  @override
  void onClose() {
    _countdownTimer?.cancel();
    super.onClose();
  }

}
