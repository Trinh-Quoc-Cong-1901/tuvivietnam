import 'package:dio/dio.dart';
import '../models/event_model.dart';

/// API Service for fetching events from nhac_lich_viet API
/// Service API để lấy sự kiện từ API nhac_lich_viet
class EventApiService {
  static const String baseUrl = 'https://cloudrun-v2.xemlicham.com';
  late final Dio _dio;

  EventApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
  }

  /// Fetch all events from API
  /// Lấy tất cả sự kiện từ API
  Future<List<Event>> fetchAllEvents({
    int page = 1,
    int limit = 100,
  }) async {
    try {
      final response = await _dio.get(
        '/events',
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final eventsData = response.data['responseObject']['events'] as List?;
        if (eventsData == null) {
          return [];
        }

        return eventsData.map((e) => Event.fromJson(e)).toList();
      }

      return [];
    } on DioException catch (e) {
      print('Error fetching events from API: ${e.message}');
      return [];
    } catch (e) {
      print('Unexpected error: $e');
      return [];
    }
  }

  /// Fetch upcoming events (events in the future)
  /// Lấy các sự kiện sắp tới (sự kiện trong tương lai)
  Future<List<Event>> fetchUpcomingEvents({
    int limit = 10,
  }) async {
    try {
      print('🔍 Fetching all events from API...');
      final allEvents = await fetchAllEvents(limit: limit * 3); // Fetch more to filter
      print('📊 Total events from API: ${allEvents.length}');

      if (allEvents.isEmpty) {
        print('⚠️ No events returned from API');
        return [];
      }

      // Log all events for debugging with annual event handling
      for (var event in allEvents) {
        print('📅 Event: ${event.title} - Original Date: ${event.eventDate} - Actual Date: ${event.actualEventDate} - Days Until: ${event.getDaysUntil()} - IsUpcoming: ${event.isUpcoming}');
      }

      // Filter upcoming events and sort by actual event date
      final upcomingEvents = allEvents
          .where((event) => event.isUpcoming)
          .toList()
        ..sort((a, b) => a.actualEventDate.compareTo(b.actualEventDate));

      print('✅ Filtered ${upcomingEvents.length} upcoming events');

      // Return only the requested number of events
      final result = upcomingEvents.take(limit).toList();
      print('📋 Returning ${result.length} upcoming events');
      return result;
    } catch (e) {
      print('❌ Error fetching upcoming events: $e');
      return [];
    }
  }

  /// Fetch events for specific month and year
  /// Lấy sự kiện cho tháng và năm cụ thể
  Future<List<Event>> fetchEventsForMonth({
    required int year,
    required int month,
  }) async {
    try {
      final allEvents = await fetchAllEvents();

      // Filter events by month and year
      final monthlyEvents = allEvents
          .where((event) =>
              event.eventDate.year == year &&
              event.eventDate.month == month)
          .toList()
        ..sort((a, b) => a.eventDate.compareTo(b.eventDate));

      return monthlyEvents;
    } catch (e) {
      print('Error fetching events for month: $e');
      return [];
    }
  }
}