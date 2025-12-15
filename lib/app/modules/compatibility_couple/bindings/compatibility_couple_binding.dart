import 'package:get/get.dart';
import '../controllers/compatibility_couple_controller.dart';

class CompatibilityCoupleBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CompatibilityCoupleController>(
      () => CompatibilityCoupleController(),
    );
  }
}
