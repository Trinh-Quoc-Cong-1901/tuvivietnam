import 'package:get/get.dart';

import '../controllers/horoscope_create_controller.dart';

class HoroscopeCreateBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HoroscopeCreateController>(() => HoroscopeCreateController());
  }
}
