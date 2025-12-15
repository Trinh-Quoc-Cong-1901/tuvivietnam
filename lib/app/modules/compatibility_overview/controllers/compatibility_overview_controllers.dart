import 'package:get/get.dart';

class CompatibilityOverviewController extends GetxController {
  void navigateToDetail(int sectionIndex) {
    Get.toNamed(
      '/compatibility-detail',
      arguments: {'initialIndex': sectionIndex},
    );
  }

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }
}
