import 'package:get/get.dart';
import '../controllers/compatibility_result_controller.dart';

class CompatibilityResultBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CompatibilityResultController>(
      () => CompatibilityResultController(),
      fenix: true,
    );
  }
}
