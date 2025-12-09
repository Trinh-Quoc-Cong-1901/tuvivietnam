import 'package:get/get.dart';

import '../controllers/premium_upgrade_controller.dart';

class PremiumUpgradeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<PremiumUpgradeController>(
      PremiumUpgradeController(),
    );
  }
}