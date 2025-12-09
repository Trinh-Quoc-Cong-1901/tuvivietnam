import 'package:get/get.dart';

class MainController extends GetxController {
  var tabIndex = 0.obs; // Default to Luận giải (index 0)

  @override
  void onInit() {
    super.onInit();
    print('🚀 MainController onInit() called - tabIndex initialized to ${tabIndex.value}');
  }

  void changeTabIndex(int index) {
    print('📱 Changing tab index from ${tabIndex.value} to $index');
    tabIndex.value = index;
  }
}