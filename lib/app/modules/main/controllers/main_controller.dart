import 'package:get/get.dart';

class MainController extends GetxController {
  var tabIndex = 0.obs; // Default to Luận giải (index 0)

  @override
  void onInit() {
    super.onInit();
    print('🚀 MainController onInit() called - tabIndex initialized to ${tabIndex.value}');

    // Check for initial tab from arguments
    _checkInitialTabFromArguments();
  }

  void _checkInitialTabFromArguments() {
    try {
      final arguments = Get.arguments;
      if (arguments != null && arguments is Map<String, dynamic>) {
        final initialTab = arguments['initialTab'] as int?;
        if (initialTab != null && initialTab >= 0 && initialTab <= 3) {
          tabIndex.value = initialTab;
          print('📱 Set initial tab from arguments: $initialTab');
        }
      }
    } catch (e) {
      print('⚠️ Error checking initial tab arguments: $e');
    }
  }

  void changeTabIndex(int index) {
    print('📱 Changing tab index from ${tabIndex.value} to $index');
    tabIndex.value = index;
  }
}