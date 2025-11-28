import 'dart:async';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../data/models/event_model.dart';

/// Controller for event countdown screen
/// Controller cho màn hình đếm ngược sự kiện
class EventCountdownController extends GetxController {
  // Event data
  final Rx<Event?> event = Rx<Event?>(null);

  // Countdown timer values
  final days = 0.obs;
  final hours = 0.obs;
  final minutes = 0.obs;
  final seconds = 0.obs;

  // Timer instance
  Timer? _timer;

  // Animation values
  final animationValue = 0.0.obs;
  final circleAnimationValue = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    // Get event from arguments
    if (Get.arguments != null && Get.arguments is Event) {
      event.value = Get.arguments as Event;
      startCountdown();
      startAnimations();
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  /// Start countdown timer
  /// Bắt đầu đếm ngược
  void startCountdown() {
    if (event.value == null) return;

    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      updateCountdown();
    });

    // Initial update
    updateCountdown();
  }

  /// Update countdown values
  /// Cập nhật giá trị đếm ngược
  void updateCountdown() {
    if (event.value == null) return;

    final now = DateTime.now();
    final targetDate = event.value!.actualEventDate;

    // Create target datetime with event time
    final eventTimeParts = event.value!.eventTime.split(':');
    final targetDateTime = DateTime(
      targetDate.year,
      targetDate.month,
      targetDate.day,
      int.tryParse(eventTimeParts[0]) ?? 0,
      int.tryParse(eventTimeParts[1]) ?? 0,
    );

    final difference = targetDateTime.difference(now);

    if (difference.isNegative) {
      // Event has passed
      days.value = 0;
      hours.value = 0;
      minutes.value = 0;
      seconds.value = 0;
      _timer?.cancel();
      return;
    }

    days.value = difference.inDays;
    hours.value = difference.inHours % 24;
    minutes.value = difference.inMinutes % 60;
    seconds.value = difference.inSeconds % 60;
  }

  /// Start animations
  /// Bắt đầu animation
  void startAnimations() {
    // Animate main content
    Future.delayed(Duration(milliseconds: 300), () {
      animationValue.value = 1.0;
    });

    // Animate circle dots
    Timer.periodic(Duration(milliseconds: 2000), (timer) {
      circleAnimationValue.value = circleAnimationValue.value == 0.0 ? 1.0 : 0.0;
    });
  }

  /// Get formatted date string
  /// Lấy chuỗi ngày đã format
  String get formattedEventDate {
    if (event.value == null) return '';

    final eventDate = event.value!.actualEventDate;

    // Map weekdays to Vietnamese
    final weekdayMap = {
      1: 'Thứ Hai',
      2: 'Thứ Ba',
      3: 'Thứ Tư',
      4: 'Thứ Năm',
      5: 'Thứ Sáu',
      6: 'Thứ Bảy',
      7: 'Chủ Nhật',
    };

    final weekday = weekdayMap[eventDate.weekday] ?? '';
    final formattedDate = DateFormat('dd/MM/yyyy').format(eventDate);

    return '$weekday, $formattedDate';
  }

  /// Get lunar date string if available
  /// Lấy chuỗi ngày âm lịch nếu có
  String get lunarDateString {
    if (event.value == null) return '';

    if (event.value!.isLunar && event.value!.originalLunarDate != null) {
      final lunarDate = event.value!.originalLunarDate!;
      return '(${lunarDate.day}/${lunarDate.month} Âm lịch)';
    }

    // For non-lunar events, generate approximate lunar date
    final solarDate = event.value!.actualEventDate;
    final lunarDay = ((solarDate.day + 10) % 30) + 1;
    final lunarMonth = ((solarDate.month + 1) % 12) + 1;

    return '($lunarDay/$lunarMonth Âm lịch)';
  }

  /// Navigate back
  /// Quay lại màn hình trước
  void goBack() {
    Get.back();
  }
}