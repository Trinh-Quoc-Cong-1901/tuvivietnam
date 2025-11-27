import 'package:get/get.dart';

class MainController extends GetxController {
  var tabIndex = 2.obs; // Default to Tiện ích (index 2)

  void changeTabIndex(int index) {
    tabIndex.value = index;
  }
}