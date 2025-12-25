import 'package:get/get.dart';
import '../controllers/xem_ngay_tot_xau_controller.dart';

class XemNgayTotXauBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<XemNgayTotXauController>(
      () => XemNgayTotXauController(),
    );
  }
}