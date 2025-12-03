import 'package:get/get.dart';
import '../controllers/horoscope_interpretation_controller.dart';

class HoroscopeInterpretationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HoroscopeInterpretationController>(
      () => HoroscopeInterpretationController(),
    );
  }
}