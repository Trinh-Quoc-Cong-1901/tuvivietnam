import 'package:get/get.dart';

import '../controllers/horoscope_result_controller.dart';

class HoroscopeResultBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HoroscopeResultController>(() => HoroscopeResultController());
  }
}