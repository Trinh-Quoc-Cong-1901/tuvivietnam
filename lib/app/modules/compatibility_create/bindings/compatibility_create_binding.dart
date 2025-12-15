import 'package:get/get.dart';
import '../controllers/compatibility_create_controller.dart';

class CompatibilityCreateBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CompatibilityCreateController>(
      () => CompatibilityCreateController(),
    );
  }
}
