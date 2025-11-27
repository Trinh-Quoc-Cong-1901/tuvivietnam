import 'package:get/get.dart';

import '../controllers/main_controller.dart';
import '../../horoscope/controllers/horoscope_controller.dart';
import '../../compatibility/controllers/compatibility_controller.dart';
import '../../utilities/controllers/utilities_controller.dart';
import '../../profile/controllers/profile_controller.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MainController>(() => MainController());
    // Lazy put all tab controllers
    Get.lazyPut<HoroscopeController>(() => HoroscopeController());
    Get.lazyPut<CompatibilityController>(() => CompatibilityController());
    Get.lazyPut<UtilitiesController>(() => UtilitiesController());
    Get.lazyPut<ProfileController>(() => ProfileController());
  }
}