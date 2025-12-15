import 'package:get/get.dart';
import '../controllers/compatibility_card_controller.dart';

class CompatibilityCardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CompatibilityCardController>(
      () => CompatibilityCardController(),
    );
  }
}
