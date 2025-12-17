import 'package:get/get.dart';
import '../../../data/services/event_api_service.dart';
import '../../../data/models/event_model.dart' as models;

/// Controller for events list screen
/// Controller cho màn hình danh sách sự kiện
class EventsListController extends GetxController {
  // Loading states
  final isLoading = false.obs;
  final isRefreshing = false.obs;

  // Events data
  final allEvents = <models.Event>[].obs;
  final filteredEvents = <models.Event>[].obs;

  // Search functionality
  final isSearchMode = false.obs;
  final searchQuery = ''.obs;

  // Event API service
  late final EventApiService _eventApiService;

  @override
  void onInit() {
    super.onInit();
    _eventApiService = EventApiService();
    // Initialize filtered events as empty
    filteredEvents.assignAll([]);
    loadEvents();
  }

  /// Load all events from API
  /// Tải tất cả sự kiện từ API
  Future<void> loadEvents() async {
    try {
      isLoading.value = true;
      print('🔄 Loading all events from API...');

      // Fetch all events from API
      final apiEvents = await _eventApiService.fetchAllEvents();
      print('📊 API returned ${apiEvents.length} total events');

      // Sort events by date (upcoming first, then past events)
      apiEvents.sort((a, b) {
        final aDaysUntil = a.getDaysUntil();
        final bDaysUntil = b.getDaysUntil();

        // If both are upcoming or both are past, sort by days until
        if ((aDaysUntil >= 0 && bDaysUntil >= 0) || (aDaysUntil < 0 && bDaysUntil < 0)) {
          return aDaysUntil.compareTo(bDaysUntil);
        }
        // Upcoming events come first
        if (aDaysUntil >= 0 && bDaysUntil < 0) return -1;
        if (aDaysUntil < 0 && bDaysUntil >= 0) return 1;
        return 0;
      });

      allEvents.assignAll(apiEvents);
      filteredEvents.assignAll(apiEvents);
      print('✅ Successfully loaded ${apiEvents.length} events');

    } catch (e) {
      print('❌ Error loading events: $e');
      allEvents.clear(); // Clear data if API fails
      filteredEvents.clear();

      Get.snackbar(
        'Lỗi',
        'Không thể tải dữ liệu sự kiện. Vui lòng thử lại.',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Refresh events data
  /// Làm mới dữ liệu sự kiện
  Future<void> refreshEvents() async {
    try {
      isRefreshing.value = true;
      await loadEvents();
      // Re-apply search filter if in search mode
      if (isSearchMode.value && searchQuery.value.isNotEmpty) {
        searchEvents(searchQuery.value);
      }
    } finally {
      isRefreshing.value = false;
    }
  }


  /// Toggle search mode
  /// Bật/tắt chế độ tìm kiếm
  void toggleSearchMode() {
    isSearchMode.value = !isSearchMode.value;
    if (!isSearchMode.value) {
      // Clear search when exiting search mode
      searchQuery.value = '';
      filteredEvents.assignAll(allEvents);
    } else {
      // When entering search mode, show empty state until user types
      filteredEvents.clear();
      searchQuery.value = '';
    }
  }

  /// Remove Vietnamese accents from text
  /// Loại bỏ dấu tiếng Việt khỏi text
  String _removeAccents(String text) {
    final Map<String, String> accentMap = {
      'à': 'a', 'á': 'a', 'ạ': 'a', 'ả': 'a', 'ã': 'a',
      'â': 'a', 'ầ': 'a', 'ấ': 'a', 'ậ': 'a', 'ẩ': 'a', 'ẫ': 'a',
      'ă': 'a', 'ằ': 'a', 'ắ': 'a', 'ặ': 'a', 'ẳ': 'a', 'ẵ': 'a',
      'è': 'e', 'é': 'e', 'ẹ': 'e', 'ẻ': 'e', 'ẽ': 'e',
      'ê': 'e', 'ề': 'e', 'ế': 'e', 'ệ': 'e', 'ể': 'e', 'ễ': 'e',
      'ì': 'i', 'í': 'i', 'ị': 'i', 'ỉ': 'i', 'ĩ': 'i',
      'ò': 'o', 'ó': 'o', 'ọ': 'o', 'ỏ': 'o', 'õ': 'o',
      'ô': 'o', 'ồ': 'o', 'ố': 'o', 'ộ': 'o', 'ổ': 'o', 'ỗ': 'o',
      'ơ': 'o', 'ờ': 'o', 'ớ': 'o', 'ợ': 'o', 'ở': 'o', 'ỡ': 'o',
      'ù': 'u', 'ú': 'u', 'ụ': 'u', 'ủ': 'u', 'ũ': 'u',
      'ư': 'u', 'ừ': 'u', 'ứ': 'u', 'ự': 'u', 'ử': 'u', 'ữ': 'u',
      'ỳ': 'y', 'ý': 'y', 'ỵ': 'y', 'ỷ': 'y', 'ỹ': 'y',
      'đ': 'd',
      // Uppercase versions
      'À': 'A', 'Á': 'A', 'Ạ': 'A', 'Ả': 'A', 'Ã': 'A',
      'Â': 'A', 'Ầ': 'A', 'Ấ': 'A', 'Ậ': 'A', 'Ẩ': 'A', 'Ẫ': 'A',
      'Ă': 'A', 'Ằ': 'A', 'Ắ': 'A', 'Ặ': 'A', 'Ẳ': 'A', 'Ẵ': 'A',
      'È': 'E', 'É': 'E', 'Ẹ': 'E', 'Ẻ': 'E', 'Ẽ': 'E',
      'Ê': 'E', 'Ề': 'E', 'Ế': 'E', 'Ệ': 'E', 'Ể': 'E', 'Ễ': 'E',
      'Ì': 'I', 'Í': 'I', 'Ị': 'I', 'Ỉ': 'I', 'Ĩ': 'I',
      'Ò': 'O', 'Ó': 'O', 'Ọ': 'O', 'Ỏ': 'O', 'Õ': 'O',
      'Ô': 'O', 'Ồ': 'O', 'Ố': 'O', 'Ộ': 'O', 'Ổ': 'O', 'Ỗ': 'O',
      'Ơ': 'O', 'Ờ': 'O', 'Ớ': 'O', 'Ợ': 'O', 'Ở': 'O', 'Ỡ': 'O',
      'Ù': 'U', 'Ú': 'U', 'Ụ': 'U', 'Ủ': 'U', 'Ũ': 'U',
      'Ư': 'U', 'Ừ': 'U', 'Ứ': 'U', 'Ự': 'U', 'Ử': 'U', 'Ữ': 'U',
      'Ỳ': 'Y', 'Ý': 'Y', 'Ỵ': 'Y', 'Ỷ': 'Y', 'Ỹ': 'Y',
      'Đ': 'D',
    };

    String result = text;
    accentMap.forEach((accent, replacement) {
      result = result.replaceAll(accent, replacement);
    });
    return result.toLowerCase();
  }

  /// Perform search with accent-insensitive matching
  /// Thực hiện tìm kiếm không phân biệt dấu
  void searchEvents(String query) {
    searchQuery.value = query;
    if (query.isEmpty) {
      filteredEvents.assignAll(allEvents);
    } else {
      final normalizedQuery = _removeAccents(query.trim());
      final results = allEvents.where((event) {
        final normalizedTitle = _removeAccents(event.title);
        final normalizedDescription = _removeAccents(event.description);

        // Search in both title and description
        return normalizedTitle.contains(normalizedQuery) ||
               normalizedDescription.contains(normalizedQuery);
      }).toList();
      filteredEvents.assignAll(results);
    }
  }

  /// Get events to display (filtered or all)
  /// Lấy danh sách sự kiện để hiển thị
  List<models.Event> get eventsToDisplay {
    final events = isSearchMode.value ? filteredEvents : allEvents;
    return events.where((event) => event.getDaysUntil() >= 0).toList();
  }

  /// Get events categorized by status
  /// Lấy sự kiện được phân loại theo trạng thái
  List<models.Event> get upcomingEvents =>
      allEvents.where((event) => event.getDaysUntil() >= 0).toList();

  List<models.Event> get pastEvents =>
      allEvents.where((event) => event.getDaysUntil() < 0).toList();
}