import 'package:get/get.dart';

import '../controllers/compatibility_controller.dart';

class CompatibilityBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<CompatibilityController>(CompatibilityController());
  }
}