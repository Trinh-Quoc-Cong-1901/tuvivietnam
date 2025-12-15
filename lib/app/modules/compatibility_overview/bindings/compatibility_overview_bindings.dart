import 'package:get/get.dart';
import '../controllers/compatibility_overview_controllers.dart';

class CompatibilityOverviewBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CompatibilityOverviewController>(
      () => CompatibilityOverviewController(),
    );
  }
}
