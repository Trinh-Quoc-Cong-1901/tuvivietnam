import 'package:get/get.dart';
import '../controllers/horoscope_palace_detail_controller.dart';

class HoroscopePalaceDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<HoroscopePalaceDetailController>(
      HoroscopePalaceDetailController(),
      permanent: false, // Allow deletion
    );
  }
}