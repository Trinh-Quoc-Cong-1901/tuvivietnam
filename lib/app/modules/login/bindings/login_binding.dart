import 'package:get/get.dart';

import '../controllers/login_controller.dart';

/// Login binding for dependency injection
/// Binding cho màn hình đăng nhập để quản lý dependency injection
class LoginBinding extends Bindings {
  @override
  void dependencies() {
    // Initialize LoginController immediately to avoid reactive issues
    Get.put<LoginController>(
      LoginController(),
    );
  }
}