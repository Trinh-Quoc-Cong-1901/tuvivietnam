import 'package:get/get.dart';

import '../controllers/main_controller.dart';
import '../../horoscope/controllers/horoscope_controller.dart';
import '../../compatibility/controllers/compatibility_controller.dart';
import '../../utilities/controllers/utilities_controller.dart';
import '../../profile/controllers/profile_controller.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<MainController>(MainController());
    // Put all tab controllers to avoid reactive issues
    Get.put<HoroscopeController>(HoroscopeController());
    Get.put<CompatibilityController>(CompatibilityController());
    Get.put<UtilitiesController>(UtilitiesController());
    Get.put<ProfileController>(ProfileController());
  }
}