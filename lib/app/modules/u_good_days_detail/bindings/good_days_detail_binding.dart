import 'package:get/get.dart';
import '../controllers/good_days_detail_controller.dart';

/// Binding cho Good Days Detail module
class GoodDaysDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GoodDaysDetailController>(
      () => GoodDaysDetailController(),
    );
  }
}