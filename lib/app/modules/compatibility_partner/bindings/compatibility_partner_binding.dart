import 'package:get/get.dart';
import '../controllers/compatibility_partner_controller.dart';

class CompatibilityPartnerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CompatibilityPartnerController>(
      () => CompatibilityPartnerController(),
    );
  }
}