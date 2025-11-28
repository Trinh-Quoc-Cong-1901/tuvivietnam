import 'package:get/get.dart';

import '../controllers/event_countdown_controller.dart';

/// Binding for Event Countdown screen
/// Binding cho màn hình đếm ngược sự kiện
class EventCountdownBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EventCountdownController>(
      () => EventCountdownController(),
    );
  }
}