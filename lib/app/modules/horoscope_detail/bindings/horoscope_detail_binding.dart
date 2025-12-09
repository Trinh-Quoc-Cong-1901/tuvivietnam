import 'package:get/get.dart';

import '../controllers/horoscope_detail_controller.dart';

class HoroscopeDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<HoroscopeDetailController>(HoroscopeDetailController());
  }
}