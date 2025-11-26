import 'package:intl/intl.dart';
import '../../utils/lunar_utils.dart';

/// Simple Event model for tuvivietnam app
/// Model sự kiện đơn giản cho ứng dụng tuvivietnam
class Event {
  final String id;
  final String title;
  final String description;
  final DateTime eventDate;
  final String eventTime;
  final String? eventType;
  final bool isLunar;
  final DateTime? originalLunarDate;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.eventDate,
    required this.eventTime,
    this.eventType,
    this.isLunar = false,
    this.originalLunarDate,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    DateTime eventDateDateTime;
    DateTime? originalLunarDate;
    bool isLunar = json['isLunar'] == true;

    if (isLunar && json['eventDate'] != null) {
      originalLunarDate = DateTime.parse(json['eventDate']);
      // Convert lunar date to solar date using LunarUtils
      try {
        eventDateDateTime = LunarUtils.convertLunarToSolar(originalLunarDate);
      } catch (e) {
        print('Error converting lunar date to solar: $e');
        eventDateDateTime = originalLunarDate; // Fallback to original
      }
    } else if (json['eventDate'] != null) {
      eventDateDateTime = DateTime.parse(json['eventDate']);
    } else {
      eventDateDateTime = DateTime.now();
    }

    return Event(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      eventDate: eventDateDateTime,
      eventTime: json['eventTime'] ?? '00:00',
      eventType: json['eventType'],
      isLunar: isLunar,
      originalLunarDate: originalLunarDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'eventDate': eventDate.toIso8601String(),
      'eventTime': eventTime,
      'eventType': eventType,
      'isLunar': isLunar,
      'originalLunarDate': originalLunarDate?.toIso8601String(),
    };
  }

  /// Get formatted date string
  /// Lấy chuỗi ngày đã format
  String getFormattedDate() {
    if (isLunar && originalLunarDate != null) {
      return '${originalLunarDate!.day.toString().padLeft(2, '0')}/${originalLunarDate!.month.toString().padLeft(2, '0')} AL';
    }

    // For annual recurring events, show the actual event date for this/next year
    if (eventDate.year < 2000) {
      final actualDate = actualEventDate;
      return DateFormat('dd/MM/yyyy').format(actualDate);
    } else {
      // For specific year events, use original date
      return DateFormat('dd/MM/yyyy').format(eventDate);
    }
  }

  /// Get lunar date display string
  /// Lấy chuỗi hiển thị ngày âm lịch
  String getLunarDateString() {
    if (isLunar && originalLunarDate != null) {
      return '${originalLunarDate!.day.toString().padLeft(2, '0')}-${originalLunarDate!.month} âm lịch';
    }
    return '';
  }

  /// Get days until event (handles annual recurring events)
  /// Lấy số ngày còn lại đến sự kiện (xử lý sự kiện thường niên)
  int getDaysUntil() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Check if this is likely an annual recurring event (event year is very old or historical)
    if (eventDate.year < 2000) {
      // This is an annual recurring event, calculate for current or next year
      final currentYearEvent = DateTime(now.year, eventDate.month, eventDate.day);
      final nextYearEvent = DateTime(now.year + 1, eventDate.month, eventDate.day);

      // If the event already passed this year, use next year
      if (currentYearEvent.isBefore(today)) {
        return nextYearEvent.difference(today).inDays;
      } else {
        return currentYearEvent.difference(today).inDays;
      }
    } else {
      // Regular event with specific year
      final eventDay = DateTime(eventDate.year, eventDate.month, eventDate.day);
      return eventDay.difference(today).inDays;
    }
  }

  /// Check if event is upcoming (in the future)
  /// Kiểm tra xem sự kiện có sắp diễn ra không
  bool get isUpcoming {
    return getDaysUntil() >= 0;
  }

  /// Get the actual event date for this year or next year (for annual events)
  /// Lấy ngày sự kiện thực tế cho năm này hoặc năm tới (cho sự kiện thường niên)
  DateTime get actualEventDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Check if this is likely an annual recurring event
    if (eventDate.year < 2000) {
      // This is an annual recurring event, calculate for current or next year
      final currentYearEvent = DateTime(now.year, eventDate.month, eventDate.day);
      final nextYearEvent = DateTime(now.year + 1, eventDate.month, eventDate.day);

      // If the event already passed this year, use next year
      if (currentYearEvent.isBefore(today)) {
        return nextYearEvent;
      } else {
        return currentYearEvent;
      }
    } else {
      // Regular event with specific year
      return eventDate;
    }
  }
}

/// API Response wrapper for events
/// Wrapper response API cho sự kiện
class EventResponse {
  final bool success;
  final String message;
  final EventResponseObject responseObject;
  final int statusCode;

  EventResponse({
    required this.success,
    required this.message,
    required this.responseObject,
    required this.statusCode,
  });

  factory EventResponse.fromJson(Map<String, dynamic> json) {
    return EventResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      responseObject: EventResponseObject.fromJson(json['responseObject'] ?? {}),
      statusCode: json['statusCode'] ?? 400,
    );
  }
}

class EventResponseObject {
  final List<Event> events;
  final int total;

  EventResponseObject({
    required this.events,
    required this.total,
  });

  factory EventResponseObject.fromJson(Map<String, dynamic> json) {
    return EventResponseObject(
      events: (json['events'] as List<dynamic>?)
              ?.map((e) => Event.fromJson(e))
              .toList() ??
          [],
      total: json['total'] ?? 0,
    );
  }
}