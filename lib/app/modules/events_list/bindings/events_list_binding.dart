import 'package:get/get.dart';

import '../controllers/events_list_controller.dart';

/// Events list binding for dependency injection
/// Binding cho màn hình danh sách sự kiện để quản lý dependency injection
class EventsListBinding extends Bindings {
  @override
  void dependencies() {
    // Initialize EventsListController immediately to avoid reactive issues
    Get.put<EventsListController>(
      EventsListController(),
    );
  }
}