import 'package:get/get.dart';
import '../controllers/compatibility_detail_controller.dart';

class CompatibilityDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CompatibilityDetailController>(
      () => CompatibilityDetailController(),
    );
  }
}
