import 'package:get/get.dart';

class CompatibilityDetailController extends GetxController {
  var currentIndex = 0.obs;
  var isDropdownOpen = false.obs;

  final List<String> sections = [
    'Tình cảm & duyên phận',
    'Phong cách làm việc',
    'Sự nghiệp & tài chính',
    'Gia đạo & đời sống chung',
    'Duyên con cái',
    'Nghiệp duyên & hậu vận',
    'Lời khuyên',
  ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null && args['initialIndex'] != null) {
      // Adjust index because we removed "Tổng quan" (was index 0)
      // Now: index 1 from overview -> 0 in detail, index 2 -> 1, etc.
      int receivedIndex = args['initialIndex'] as int;
      currentIndex.value = receivedIndex - 1;

      // Ensure the index is within valid range
      if (currentIndex.value < 0) {
        currentIndex.value = 0;
      } else if (currentIndex.value >= sections.length) {
        currentIndex.value = sections.length - 1;
      }
    }
  }

  void nextSection() {
    if (currentIndex.value < sections.length - 1) {
      currentIndex.value++;
    }
  }

  void previousSection() {
    if (currentIndex.value > 0) {
      currentIndex.value--;
    }
  }

  void selectSection(int index) {
    currentIndex.value = index;
    isDropdownOpen.value = false;
  }

  void toggleDropdown() {
    isDropdownOpen.value = !isDropdownOpen.value;
  }
}
