import 'package:get/get.dart';

import '../controllers/utilities_controller.dart';

/// Utilities binding for dependency injection
/// Binding cho màn hình tiện ích để quản lý dependency injection
class UtilitiesBinding extends Bindings {
  @override
  void dependencies() {
    // Initialize UtilitiesController when UtilitiesView is loaded
    Get.lazyPut<UtilitiesController>(
      () => UtilitiesController(),
    );
  }
}