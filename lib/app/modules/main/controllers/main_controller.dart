import 'package:get/get.dart';

class MainController extends GetxController {
  var tabIndex = 0.obs; // Default to Luận giải (index 0)

  void changeTabIndex(int index) {
    tabIndex.value = index;
  }
}